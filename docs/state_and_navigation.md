# Gestión de estado y navegación

## 1. Resumen del resultado

Este documento define el diseño objetivo de **Riverpod** para estado e inyección de dependencias, el flujo de datos entre **Presentation**, **Domain** y **Data**, la estrategia de navegación con **GoRouter** y los criterios de estados de interfaz.

La aplicación seguirá el modelo **offline-first**: la base **Drift/SQLite local es la fuente de verdad**. Los flujos de lectura y escritura terminan en la base local; no se requiere ni se presupone una API remota, Internet, Firebase, Supabase ni sincronización en la nube.

> **Estado:** diseño propuesto para P00-T05. No está implementado. El repositorio actual es un scaffold Flutter mínimo: no existen todavía Riverpod, GoRouter, Drift, SQLite, features, repositorios ni navegación.

## 2. Decisiones rápidas

| Área | Decisión objetivo |
|---|---|
| Estado | Riverpod con providers por alcance y responsabilidad; el estado de presentación se modela de forma explícita. |
| Dominio | Domain permanece en Dart puro, sin Flutter, Riverpod, Drift ni SQLite. |
| Composición | `lib/app/` actúa como composition root e inyecta implementaciones de Data; las features consumen contratos y providers expuestos. |
| Persistencia | Drift/SQLite local es la fuente de verdad; toda lectura y escritura comercial termina localmente. |
| Flujo de lectura | Presentation → use case → repository contract → Data implementation → Drift DAO → SQLite. |
| Flujo de escritura | Presentation → use case → repository contract → Data implementation → transacción Drift → SQLite → invalidación/refresh. |
| Navegación | GoRouter centraliza rutas, shell, parámetros, redirecciones y guards. |
| Rutas | Nombres, paths y feature map propuestos; **ninguna ruta está implementada**. |
| Estados | Loading, success, empty, error, refreshing, updating, submitting y disabled tienen criterios y transiciones explícitas. |
| Fuera de alcance | Reglas comerciales nuevas, endpoints remotos, autenticación obligatoria y paquetes no autorizados. |

## 3. Alcance: estado actual frente a estado objetivo

| Elemento | Estado actual verificado | Estado objetivo de este documento |
|---|---|---|
| Aplicación Flutter | Scaffold mínimo con `lib/main.dart` | Bootstrap, shell, router y features independientes. |
| Estado e inyección | No implementados | Riverpod con composition root en `lib/app/`. |
| Navegación | No implementada | GoRouter con jerarquía, paths y guards centralizados. |
| Dominio | No existe | Contratos y use cases puros en `features/*/domain/`. |
| Datos | No existen | Implementaciones de repositorios y mappers en `features/*/data/`. |
| Persistencia | No existe | Instancia única de Drift sobre SQLite local. |
| Fuente de verdad | No aplica | Base local de SQLite. |
| Operación offline | No implementada | Todas las capacidades comerciales funcionan sin Internet. |
| Pruebas | Existe un smoke test del scaffold | La estrategia completa se definirá en P00-T07. |

### 3.1 Límites de esta decisión

- Este documento no implementa providers, rutas, estados ni dependencias.
- No modifica ni amplía las invariantes definidas en `docs/domain_model.md`.
- No presupone una API remota ni un proceso de sincronización.
- Los nombres propuestos son una base de implementación y pueden ajustarse sin alterar las reglas arquitectónicas.
- Las versiones de paquetes se resolverán cuando se incorpore el stack; este documento no fija versiones.

## 4. Diseño de Riverpod

### 4.1 Responsabilidades

Riverpod cumple dos funciones separadas:

1. **Gestión de estado:** expone el estado de lectura, mutación y formulario asociado a una pantalla.
2. **Inyección de dependencias:** permite construir use cases, repositorios y colaboradores sin que Presentation acceda a Data.

Un provider no debe combinar responsabilidades sin relación. Un provider de estado no crea un DAO y un provider de infraestructura no decide cómo se presenta un error.

### 4.2 Taxonomía de providers

| Tipo | Alcance y propietario | Uso recomendado | Ejemplo de nombre |
|---|---|---|---|
| Provider de infraestructura | App | Dependencias sin estado, como database, router o servicio de navegación. | `appDatabaseProvider`, `routerProvider` |
| Provider de contrato/adaptador | App o feature | Expone un contrato de Domain y una implementación concreta de Data. | `productRepositoryProvider`, `purchaseRepositoryProvider` |
| Provider de use case | App o feature | Inyecta dependencias y expone una operación de Domain. | `getProductsUseCaseProvider`, `confirmPurchaseUseCaseProvider` |
| Provider de parámetros | Feature | Reutiliza una consulta o estado con filtros identificables. | `productListProvider(categoryId, query, isBasic)` |
| Async provider de lectura | Feature | Carga datos locales y modela loading/success/error. | `productListProvider` |
| Notifier/AsyncNotifier de pantalla | Feature | Coordina acciones, mutaciones, refreshing, updating y submitting. | `productFormNotifierProvider` |
| Provider de derivado | Feature o App | Calcula un valor a partir de otro estado, sin efectos duplicados. | `selectedOrderTotalsProvider` |
| Provider de comando efímero | Feature | Ejecuta una acción puntual sin conservar un estado global de comando. | `deleteProductCommandProvider` |

Los nombres son orientativos. La regla normativa es que el **nombre y el tipo del provider expresen su propósito**, no el framework usado internamente.

### 4.3 Ciclo de vida y propiedad

| Alcance | Uso | Reglas |
|---|---|---|
| App | Base de datos, router, configuración de app, servicios transversales. | Una sola instancia; se crea y destruye con la aplicación. |
| Ruta | Estado estrictamente ligado a una pantalla o a parámetros de ruta. | Se reinicia al abandonar la ruta salvo necesidad explícita de continuidad. |
| Pantalla/feature | Listados, formularios, filtros y acciones de una feature. | Propiedad de la feature; no se comparte por conveniencia con otra feature. |
| Solicitud | Consulta asíncrona puntual. | El resultado puede descartarse al salir de la pantalla. |
| Mutación | Operación de escritura. | El notifier conserva el estado de la acción mientras la pantalla la necesita. |

Reglas:

- Un provider global no se crea por falta de una clasificación correcta; primero se define su propietario y ciclo de vida.
- Los providers de lectura pueden usar caché mientras la pantalla permanezca activa; no se introduce estado global de listas por defecto.
- `autoDispose` es el valor conceptual por defecto para lecturas y estado de pantalla que no deba sobrevivir a la salida.
- Se conserva estado con `keepAlive` únicamente cuando hay una justificación explícita, por ejemplo continuidad de filtros o un resumen compartido con propósito definido.
- Una instancia de `AppDatabase` pertenece al ciclo de vida de la aplicación y se comparte con todas las features mediante el composition root.
- Las mutaciones no se duplican: una misma acción no se expone desde varios providers ni se dispara desde múltiples capas.

### 4.4 Independencia del Domain

Domain no importa Riverpod ni conoce providers. La separación se materializa así:

```dart
abstract class ProductRepository {
  Future<List<Product>> getProducts({
    String? categoryId,
    String? query,
    bool? isBasic,
  });
}
```

La implementación concreta se compone fuera de Domain:

```dart
final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepositoryImpl(ref.watch(appDatabaseProvider)),
);
```

Consecuencias:

- Un caso de uso se instancia con un contrato y puede probarse con un doble de prueba.
- La capa Presentation no importa `features/*/data/`.
- La capa Data implementa contratos definidos en Domain.
- La elección entre Drift y otro mecanismo local queda encapsulada detrás del contrato.

## 5. Inyección de dependencias y raíz de composición

### 5.1 Ubicación de la composición

| Ubicación | Contenido | No debe contener |
|---|---|---|
| `lib/main.dart` | Inicialización mínima y creación del scope de la aplicación. | Lógica de negocio o construcción manual de todas las features. |
| `lib/app/bootstrap.dart` | Apertura ordenada de infraestructura, manejo de errores de arranque y entrega del `ProviderScope`. | Reglas comerciales. |
| `lib/app/providers/` | Composición de providers globales, repositorios y use cases. | Widgets o consultas Drift directas. |
| `lib/app/router/` | GoRouter, configuración de rutas, redirecciones y guards. | Reglas de negocio. |
| `lib/features/<feature>/presentation/providers/` | Estado de pantalla, filtros y acciones de la feature. | Imports de Data, DAOs, SQL o DTOs. |
| `lib/core/database/database_provider.dart` | Provider de la instancia única de `AppDatabase`. | Features o conocimiento de reglas comerciales. |

### 5.2 Composición propuesta

```text
main.dart
  → app/bootstrap.dart
    → ProviderScope
      → app/providers/
        → core/database/database_provider.dart
        → features/*/data/repositories/*_repository_impl.dart
        → features/*/domain/usecases/*_use_case.dart
      → app/router/app_router.dart
        → features/*/presentation/pages/*
```

El orden anterior describe dependencias de composición, no una cadena de imports entre features. Cada repository implementation importa el contrato de su Domain; cada caso de uso importa el contrato que necesita.

### 5.3 Propiedad de las dependencias

| Dependencia | Propietario | Consumidores |
|---|---|---|
| `AppDatabase` | `core/database/` | Data mediante DAOs; ningún DAO en Presentation. |
| Repository implementation | `features/<feature>/data/` | Raíz de composición; Presentation accede al contrato. |
| Repository contract | `features/<feature>/domain/` | Use cases y composición de Data. |
| Use case | `features/<feature>/domain/` | Presentation mediante provider. |
| GoRouter | `app/router/` | App shell y pantallas. |
| Navigation helpers | `app/router/` | Páginas que necesitan navegación tipada. |

### 5.4 Overrides de prueba

Las pruebas reemplazan el provider en el borde del contrato, no dentro de Domain ni mediante condicionales de producción:

```dart
final container = ProviderContainer(
  overrides: [
    productRepositoryProvider.overrideWithValue(FakeProductRepository()),
  ],
);
```

Criterios:

- Cada prueba usa el menor override posible: repositorio, servicio externo o estado inicial.
- Si un caso de uso tiene comportamiento no trivial, se puede exponer un provider de use case y sustituirlo completo.
- Los dobles de prueba implementan contratos de Domain; no simulan SQL para pruebas de Presentation.
- Las pruebas de Data usan Drift/SQLite real o un executor compatible, según la estrategia de P00-T07.
- No se usan estados de prueba secretos ni dependencias remotas.

## 6. Flujo de datos de extremo a extremo

### 6.1 Lectura

```mermaid
flowchart LR
    W[Widget] --> P[Presentation provider]
    P --> U[Domain use case]
    U --> R[Domain repository contract]
    R --> D[Data repository implementation]
    D --> DAO[Drift DAO]
    DAO --> DB[(Local SQLite)]
    DB -->|Domain data| D
    D -->|Domain data| U
    U -->|Domain data| P
    P -->|Render| W
```

Reglas del flujo:

1. La página solicita un provider de lectura.
2. El provider ejecuta un use case con filtros o parámetros explícitos.
3. El use case consulta un contrato de Domain; no conoce Drift ni SQL.
4. La implementación de Data ejecuta el DAO y convierte los DTOs de Drift a entidades y value objects de Domain.
5. La respuesta vuelve como tipo de Domain, nunca como DTO.
6. Presentation decide el estado visual; no conoce detalles de persistencia.

Para listados, el estado `success` puede contener una colección vacía o no vacía. La colección vacía es un resultado exitoso y se presenta como `empty`, no como `error`.

### 6.2 Escritura

```mermaid
flowchart LR
    W[Widget action] --> N[Presentation notifier]
    N --> U[Domain use case]
    U --> R[Domain repository contract]
    R --> D[Data repository implementation]
    D --> T[Drift transaction]
    T --> DB[(Local SQLite)]
    DB -->|Commit or rollback| T
    T --> N
    N -->|Invalidate and refresh| P[Affected read providers]
```

Reglas del flujo:

1. El widget emite una intención; el notifier coordina la acción y su estado visual.
2. El use case valida las reglas del Domain y solicita una operación al contrato de repositorio.
3. Data ejecuta la escritura. Si afecta varias tablas o agregados, lo hace dentro de una única transacción Drift.
4. La transacción confirma todo el conjunto o revierte todo el conjunto.
5. Solo después del commit se actualiza la UI, se invalidan lecturas afectadas y se solicita refresh.
6. Si la transacción falla, no se invalida por una escritura no confirmada y se muestra un error controlable.

Las operaciones multi-entidad conservan la intención transaccional declarada en `docs/domain_model.md` y `docs/data_persistence.md`. El mecanismo permanece oculto en Data.

### 6.3 Propagación de errores

| Origen | Tratamiento | Resultado visible |
|---|---|---|
| Validación de entrada | Se corrige junto al campo o se informa antes de iniciar la escritura. | Mensaje local y accionable. |
| Regla de Domain | El use case devuelve el fallo tipado. | Mensaje comprensible, sin excepción técnica. |
| No encontrado | La pantalla de detalle muestra `dataUnavailable` o estado vacío de entidad, según el contexto. | Opción de volver o cerrar. |
| Conflicto o restricción | Se traduce a un fallo de dominio/presentación estable. | Explicación y acción correctiva cuando exista. |
| Persistencia | La implementación de Data captura el error técnico y lo traduce a `Failure`. | Error persistente con opción de reintento seguro. |
| Arranque de base local | `bootstrap` impide abrir la aplicación con datos no disponibles. | Estado `dataUnavailable` con salida/reintento controlado. |

Propuesta no cerrada: `Either<Failure, T>` como resultado de contratos y use cases, según `docs/domain_model.md`; la ubicación de `Failure` y `Either` queda pendiente de P00-T06/P00-T07. Las excepciones técnicas no deben escapar a Presentation.

### 6.4 Invalidación y refresh

- Una escritura exitosa invalida únicamente los providers de lectura afectados por esa operación.
- La invalidación provoca una nueva lectura desde SQLite; no existe caché remota.
- Una actualización directa de estado puede evitar un parpadeo y luego se valida con refresh en segundo plano.
- La actualización conserva los datos previos visibles mientras la consulta está en curso.
- Un provider derivado se invalida por la dependencia que lo alimenta, sin duplicar cálculos.
- Las relaciones entre features se coordinan por contratos y casos de uso; una feature no invalida directamente providers internos de otra feature.
- El mecanismo concreto de invalidación cruzada entre features queda abierto hasta P00-T06/P00-T07.

### 6.5 Dirección de dependencias

| Capa | Puede depender de | Nunca depende de |
|---|---|---|
| Presentation | Domain, Riverpod, `shared/`, `app/` | Data, Drift, SQLite, DAOs, SQL, DTOs. |
| Domain | Dart puro, contratos y Core puro | Flutter, Riverpod, Drift, SQLite, Presentation, Data. |
| Data | contratos de Domain, `core/database/`, Drift | Presentation, App, Data de otra feature. |
| Core | dependencias técnicas y Dart puro | Features. |
| App | Core, providers, router y features para composición | Reglas de negocio; no reemplaza capas internas. |

## 7. Estados de interfaz

### 7.1 Criterios

| Estado | Criterio | Presentación mínima | Acción permitida |
|---|---|---|---|
| `loading` | Primera lectura sin datos utilizables. | Indicador de carga y contexto de la pantalla. | Esperar; no duplicar la solicitud. |
| `success` | La operación terminó correctamente y hay datos no vacíos. | Contenido principal. | Navegar, editar o iniciar acciones permitidas. |
| `empty` | La operación terminó correctamente y la colección está vacía. | Explicación y acción de creación o siguiente paso. | Crear, filtrar o volver. |
| `error` | La operación falló y no hay datos válidos para representar el resultado. | Mensaje comprensible y reintento cuando sea seguro. | Reintentar, corregir o volver. |
| `refreshing` | Hay datos previos y se está releyendo desde SQLite. | Datos anteriores visibles con indicador discreto. | Navegar o cancelar si la consulta lo admite. |
| `updating` | Una mutación local está en curso. | Datos conservados y acción afectada deshabilitada. | Esperar; impedir la misma acción duplicada. |
| `submitting` | Un formulario o comando de escritura está pendiente. | Progreso en la acción de guardar y feedback de alcance. | Corregir antes de enviar; no reenviar durante el envío. |
| `disabled` | La acción no cumple precondiciones de UI, como validación o permiso local. | Control deshabilitado con motivo visible cuando corresponda. | Corregir la precondición; no ejecutar. |

### 7.2 `offline` y `data unavailable`

- `offline` no es un error: es el modo normal de operación. La aplicación funciona sin Internet porque SQLite local es la fuente de verdad.
- No se implementa un estado conectado/desconectado como requisito de negocio ni una acción de "sincronizar".
- `data unavailable` representa indisponibilidad de datos locales o infraestructura local, por ejemplo una base que no puede abrirse o leerse.
- `data unavailable` es un error de arranque o de lectura con contexto específico; no se confunde con `empty`.
- `empty` significa que la fuente local está disponible y el filtro actual no devuelve registros.

### 7.3 Transiciones explícitas

| Desde | Evento | A | Regla |
|---|---|---|---|
| `idle` | Inicio de lectura | `loading` | No hay datos previos. |
| `loading` | Lectura con resultados | `success` o `empty` | Según la colección. |
| `loading` | Fallo de lectura | `error` | Se conserva el error controlable. |
| `success` | Refresh solicitado | `refreshing` | Los datos previos permanecen visibles. |
| `empty` | Refresh solicitado | `refreshing` | Se conserva la acción de estado vacío. |
| `refreshing` | Refresh exitoso | `success` o `empty` | Reemplaza datos y estado vacío. |
| `refreshing` | Fallo de refresh | `success`, `empty` o `error` con aviso | Si hay datos previos, no se descarta la vista válida. |
| `error` | Reintento | `loading` | Se repite la misma consulta. |
| `idle` o `success` | Mutación iniciada | `updating` | Acción afectada deshabilitada. |
| `updating` | Commit exitoso | `success` o `refreshing` | Se confirma feedback y se invalidan lecturas afectadas. |
| `updating` | Commit fallido | `error` de acción | La base conserva el estado previo por reversión de la transacción. |
| `idle` o `success` | Envío de formulario iniciado | `submitting` | Guardar y envío duplicado quedan deshabilitados. |
| `submitting` | Commit exitoso | `success` | Se invalidan lecturas afectadas. |
| `submitting` | Commit fallido | `error` de formulario | Se conservan entradas para corrección. |
| Cualquier estado con precondición inválida | Evaluación de formulario | `disabled` | No inicia una operación. |

### 7.4 Reglas para evitar estados conflictivos

- Una pantalla no muestra simultáneamente `loading` y `error` para la misma lectura.
- `empty` y `error` son excluyentes.
- `refreshing` y `updating` no se ejecutan concurrentemente en la misma pantalla; una escritura puede encadenar `updating → refreshing`.
- `submitting` pertenece a la acción de escritura y no sustituye el estado de los datos ya cargados.
- `disabled` es un estado derivado de precondiciones, no un evento independiente.
- Un error de refresh no elimina datos previos válidos; se distingue del error inicial sin datos.
- Cada estado tiene un único owner. Un widget no deduce `loading` a partir de una variable local distinta al provider que renderiza los datos.
- Las solicitudes duplicadas se ignoran o se cancelan según la naturaleza de la consulta; no se envían dos veces la misma mutación.

### 7.5 Reintento

| Operación | Reintento automático | Recuperación manual |
|---|---|---|
| Primera lectura | No. | Botón `Retry` que vuelve a ejecutar la consulta. |
| Refresh con datos previos | No. | Indicador de error no bloqueante y opción `Retry`. |
| Mutación | No. | Mensaje de error; el usuario puede reintentar explícitamente después de revisar el fallo. |
| Escritura con transacción | La transacción revierte y no hay estado parcial que reparar. | Se mantiene la base anterior y se ofrece reintento controlado. |
| Arranque de base local | No en loop. | Reintento de bootstrap o salida segura, según la implementación. |

## 8. Diseño de GoRouter

### 8.1 Propiedad

| Elemento | Propietario | Regla |
|---|---|---|
| Definición de rutas | `lib/app/router/app_router.dart` | Es la única fuente de verdad de paths, nombres, builders y guards. |
| Shell principal | `lib/app/router/` | Controla navegación inferior y transiciones entre ramas. |
| Parámetros y navegación tipada | `lib/app/router/typed_navigation.dart` | Métodos semánticos con IDs requeridos; no strings dispersos en widgets. |
| Guards y redirecciones | `lib/app/router/` | Solo razones de navegación explícitas; no reglas comerciales. |
| Páginas | `features/*/presentation/pages/` | Renderizan estado y ejecutan acciones; no redefinen el mapa global de rutas. |
| Intención de navegación de la feature | Página, mediante helper de navegación | La feature solicita navegar; el App layer decide la ruta válida. |

### 8.2 Nomenclatura y paths

| Elemento | Convención propuesta |
|---|---|
| Route name | Constante en inglés en `RouteName`, por ejemplo `RouteName.products`. |
| Collection path | Plural y `kebab-case`: `/products`, `/purchase-orders` no se usa; las compras son `/purchases`. |
| Entity path | Colección + `/:id`: `/products/:productId`. |
| Create path | `/products/new`, una colección separada si se necesita formulario independiente. |
| Branch path | Sección inferior principal: `/dashboard`, `/products`, `/combos`, `/orders`, `/more`. |
| Query parameters | Solo filtros necesarios y serializables: `?categoryId=...`, `?query=...`. |
| IDs | UUID string del dominio; el helper exige un valor no vacío y construye el path seguro. |

Los nombres de routes y paths son **propuestos y no implementados**.

### 8.3 Jerarquía

El destino usa un `StatefulShellRoute` con cinco ramas persistentes:

1. `/dashboard` — Inicio.
2. `/products` — Productos.
3. `/combos` — Combos.
4. `/orders` — Pedidos.
5. `/more` — Más.

`/` redirige a `/dashboard`. La rama `/more` agrupa módulos secundarios. Los módulos auxiliares que no son secciones principales siguen siendo rutas navegables desde su contexto de uso.

Jerarquía conceptual:

```text
AppShell
├── DashboardBranch
│   └── /dashboard
├── ProductsBranch
│   ├── /products
│   ├── /products/new
│   └── /products/:productId
├── CombosBranch
│   ├── /combos
│   ├── /combos/new
│   └── /combos/:comboId
├── OrdersBranch
│   ├── /orders
│   ├── /orders/new
│   └── /orders/:orderId
└── MoreBranch
    ├── /more
    ├── /more/purchases
    ├── /more/suppliers
    ├── /more/inventory
    ├── /more/customers
    ├── /more/finance
    ├── /more/profitability
    ├── /more/reports
    ├── /more/exchange-rates
    ├── /more/settings
    └── /more/competitors
```

Las rutas auxiliares de categorías, unidades, pricing, pagos y entregas pueden ser raíz o contexto según la implementación definitiva. Se mantienen fuera de las cinco ramas de navegación inferior.

### 8.4 Mapa de rutas por feature

| # | Feature | Ruta principal propuesta | Rutas secundarias propuestas | Acceso principal |
|---:|---|---|---|---|
| 1 | `dashboard` | `/dashboard` | — | Navegación inferior |
| 2 | `products` | `/products` | `/products/new`, `/products/:productId` | Navegación inferior |
| 3 | `categories` | `/categories` | `/categories/:categoryId` | Productos |
| 4 | `units` | `/units` | `/units/:unitId` | Productos y Combos |
| 5 | `exchange_rates` | `/more/exchange-rates` | `/more/exchange-rates/history` | Más y contexto de precios |
| 6 | `suppliers` | `/more/suppliers` | `/more/suppliers/:supplierId` | Más y Compras |
| 7 | `purchases` | `/more/purchases` | `/more/purchases/new`, `/more/purchases/:purchaseId` | Más y productos |
| 8 | `competitors` | `/more/competitors` | `/more/competitors/:competitorId` | Más y competencia de productos |
| 9 | `pricing` | `/pricing` | `/pricing/recalculation` | Productos, Combos y Compras |
| 10 | `combos` | `/combos` | `/combos/new`, `/combos/:comboId` | Navegación inferior |
| 11 | `inventory` | `/more/inventory` | `/more/inventory/movements`, `/more/inventory/:productId` | Más y pedidos/compras |
| 12 | `customers` | `/more/customers` | `/more/customers/:customerId` | Más y pedidos |
| 13 | `orders` | `/orders` | `/orders/new`, `/orders/:orderId` | Navegación inferior |
| 14 | `payments` | `/payments` | `/payments/:paymentId` | Pedidos y Finanzas |
| 15 | `deliveries` | `/deliveries` | `/deliveries/:deliveryId` | Pedidos |
| 16 | `finance` | `/more/finance` | `/more/finance/cash`, `/more/finance/expenses` | Más y pagos |
| 17 | `profitability` | `/more/profitability` | — | Más |
| 18 | `reports` | `/more/reports` | — | Más |
| 19 | `settings` | `/more/settings` | `/more/settings/backup` | Más |

**Todas las rutas de esta tabla están propuestas y ninguna está implementada.**

### 8.5 Parámetros de ruta

| Parámetro | Rutas | Validación |
|---|---|---|
| `productId` | `/products/:productId`, `/more/inventory/:productId` | UUID no vacío; detalle no encontrado se maneja como estado de datos. |
| `comboId` | `/combos/:comboId` | UUID no vacío. |
| `orderId` | `/orders/:orderId` | UUID no vacío. |
| `purchaseId` | `/more/purchases/:purchaseId` | UUID no vacío. |
| `customerId` | `/more/customers/:customerId` | UUID no vacío. |
| `supplierId` | `/more/suppliers/:supplierId` | UUID no vacío. |
| `paymentId` | `/payments/:paymentId` | UUID no vacío. |
| `deliveryId` | `/deliveries/:deliveryId` | UUID no vacío. |

El router valida presencia y formato básico del parámetro. Las reglas de existencia, estado y permisos de la entidad se resuelven en la lectura de dominio, no mediante redirecciones que oculten el motivo real.

### 8.6 Deep links justificados

Se habilitan deep links locales para pantallas de detalle que conservan valor al reabrir la app:

- `/products/:productId`
- `/combos/:comboId`
- `/orders/:orderId`
- `/more/purchases/:purchaseId`
- `/more/customers/:customerId`
- `/payments/:paymentId`
- `/deliveries/:deliveryId`

Justificación:

- Reanudar una tarea local sin perder el contexto.
- Abrir el mismo destino desde otras pantallas sin duplicar lógica de navegación.
- Mantener la app útil sin conexión; el deep link no implica una fuente remota.

No se definen deep links para creación, mutación o acciones sensibles. Una ruta de creación abre un formulario vacío y no ejecuta por sí misma una escritura.

### 8.7 Navegación tipada

Se usan helpers semánticos para evitar paths construidos manualmente en widgets:

```dart
extension ProductNavigation on BuildContext {
  void goToProduct(String productId) {
    goNamed(
      RouteName.productDetail,
      pathParameters: {'productId': productId},
    );
  }
}
```

Criterios:

- Cada helper expone una acción de negocio clara, como `goToProduct`, `goToOrder` o `goToMore`.
- Los IDs requeridos no son opcionales en la firma.
- La navegación con filtros usa query objects de Presentation, no mapas arbitrarios construidos en widgets.
- No se incorpora `go_router_builder` en esta decisión porque no figura en el stack autorizado; su adopción sería una decisión posterior.
- Las rutas de creación, backup, restore y otras acciones sensibles no se exponen como deep links.

### 8.8 Redirecciones y guards

| Situación | Regla propuesta | Resultado |
|---|---|---|
| Apertura de `/` | Redirección única a `/dashboard`. | Rama inicial. |
| Ruta inexistente | Ruta `not-found` dentro del shell cuando sea posible. | Mensaje y acción para volver. |
| Parámetro de ruta ausente | No se construye una ruta inválida; el helper la impide. | Error de navegación controlado. |
| Entidad no encontrada | La página de detalle resuelve el estado `data unavailable`/empty. | Sin bucle de redirección ni pérdida del contexto. |
| PIN futuro | Guard local que evalúa el estado antes de entrar a rutas protegidas. | Redirección a desbloqueo cuando el PIN esté habilitado. |
| Roles futuros | Guard por capacidad local cuando exista soporte multiusuario. | Redirección a acceso no autorizado. |
| Bootstrap local no disponible | El shell no entra a rutas de datos. | Estado global `data unavailable`. |

Los guards actuales no deben depender de red. PIN, roles y autenticación remota no forman parte de esta decisión; su futura existencia no habilita por sí sola un flujo remoto.

## 9. Reglas de navegación

1. GoRouter es la única fuente de rutas; no se usa `Navigator.push` para rutas de feature ni un segundo router.
2. Las rutas principales conservan su estado de rama en el shell; los detalles pueden ser reemplazados o apilados según la interacción.
3. Un botón de acción no navega automáticamente después de una escritura fallida.
4. Después de un commit exitoso, la navegación se decide en el notifier o en la página, no dentro de Data.
5. Las acciones `updating` y `submitting` se deshabilitan para impedir operaciones duplicadas.
6. Un deep link con un ID inválido muestra un estado de datos controlado; no ejecuta SQL ni mutaciones.
7. Las rutas de backup y restore no se consideran deep links ejecutables.
8. Los errores de navegación no muestran excepciones técnicas ni dependen de una API remota.
9. La ruta de detalle nunca decide reglas de entidad; consulta el caso de uso correspondiente.
10. El mapa de rutas se mantiene sincronizado con las 19 features y con cualquier módulo nuevo aprobado.

## 10. Consistencia y reglas de error

| Regla | Aplicación |
|---|---|
| Fuente de verdad local | Toda pantalla de negocio lee y escribe en SQLite a través de Domain. |
| Errores técnicos | Se traducen a `Failure` y mensajes comprensibles; el stack trace queda en logging técnico. |
| Vacío | Significa consulta exitosa sin registros; ofrece acción de creación o siguiente paso. |
| No disponible | Significa que no se puede leer o preparar la fuente local; no se presenta como lista vacía. |
| Escrituras | Se ejecutan de forma transaccional cuando afectan varias entidades; el fallo no deja datos parciales. |
| Historial | Refresh y recálculos no mutan snapshots históricos definidos en Domain. |
| Offline | Es el modo normal; no se bloquea ninguna acción comercial por falta de Internet. |
| Consistencia UI | Un solo provider es owner de cada estado; no se derivan flags incompatibles. |
| Retry | Lecturas con datos previos conservan la vista; las escrituras no se reintentan automáticamente. |
| Navegación | Paths y IDs se construyen en helpers; las páginas no inventan rutas paralelas. |

## 11. Trazabilidad de aceptación

| Criterio de P00-T05 | Secciones | Verificación de cobertura |
|---|---|---|
| Documentar Riverpod para estado e inyección de dependencias. | 4, 5 | Taxonomía, alcance, ownership, composition root, overrides e independencia de Domain. |
| Definir flujo entre presentación, use cases y repositorios. | 6 | Diagramas de lectura/escritura, persistencia local, errores, invalidación y dirección de dependencias. |
| Definir GoRouter y documentar rutas principales. | 8, 9 | Naming, jerarquía, parámetros, deep links, ownership, navegación tipada, guards y mapa de 19 features. |
| Establecer criterios de carga, éxito, error y actualización de datos. | 7 | Estados, transición explícita, retry, `empty`, `refreshing`, `updating`, `submitting`, `disabled` y prevención de conflictos. |

## 12. Elementos abiertos

| Elemento | Estado | Criterio de cierre |
|---|---|---|
| Versiones de `flutter_riverpod`, `go_router`, `drift` y adaptadores SQLite | Abierta; paquetes aún no instalados | Fundación técnica con versiones compatibles y `flutter pub get`. |
| Elección entre `Provider`, `FutureProvider`, `AsyncNotifier` y familias por caso concreto | Propuesta de taxonomía | Confirmar durante implementación de la primera feature. |
| Ubicación de `Failure` y `Either` | Abierta | P00-T06/P00-T07. |
| Mecanismo exacto de invalidación entre features | Abierta | P00-T06/P00-T07, sin imports Data cruzados. |
| Nombres finales de rutas y URL scheme de deep links | Propuesta | Aprobar antes de exponer deep links del sistema operativo. |
| Guards para PIN y roles | Futura | Solo cuando esas capacidades se implementen; sin dependencia remota obligatoria. |
| Comportamiento del router durante bootstrap, restore y migración | Abierta | Coordinar con el diseño de bootstrap y persistencia. |
| Rutas de reportes exportables y sus parámetros de consulta | Abierta | Depende de la forma final de reportes; no se requiere deep link mutable. |
| Paginación y carga progresiva | Abierta | Decidir por volumen real de datos; no afecta el contrato base de providers. |
| Rutas de cotización y compartido | Abierta | Mantener como acciones locales, no como operaciones que dependen de Internet. |

## 13. Referencias

| Documento | Uso en esta decisión |
|---|---|
| `PROMPT_MAESTRO.MD` | Fuente autoritativa: stack, capas, offline-first, módulos, navegación inferior y estados de UI. |
| `docs/target_architecture.md` | Clean Architecture, Feature-first, límites de dependencias, ownership y dirección de capas. |
| `docs/domain_model.md` | Contratos de repositorio, use cases, módulo boundaries, `Failure`/`Either` e invariantes. |
| `docs/data_persistence.md` | Drift/SQLite, fuente de verdad local, transacciones, DAOs y flujo Data. |
| `docs/architecture.md` | Estado real del scaffold, desviaciones y restricciones de la fase P00. |

---

**Conclusión:** el diseño propuesto mantiene la lógica comercial en Domain, la persistencia local en Data, el estado y la composición en Riverpod y las rutas en GoRouter. Todas las capacidades comerciales siguen siendo offline-first y la base SQLite local permanece como única fuente de verdad.
