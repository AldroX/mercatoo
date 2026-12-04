# Arquitectura objetivo: Clean Architecture + Feature-First

## 1. Propósito y alcance

Este documento formaliza la tarea P00-T02, «Formalizar la arquitectura objetivo Clean Architecture + Feature-First», y establece las restricciones que deberán cumplir las tareas posteriores.

La fuente de verdad arquitectónica y funcional es `PROMPT_MAESTRO.MD`. Este documento convierte sus decisiones ya expresadas en una guía técnica revisable; no modifica sus reglas comerciales ni amplía el alcance funcional aprobado.

- **DECISIÓN FORMALIZADA:** organización, capas, límites de dependencia, stack autorizado, comunicación entre módulos y restricciones offline-first que deben orientar la implementación.
- **ABIERTO:** decisiones de detalle que requieren diseño, implementación o aprobación posterior, según la sección 13.

El repositorio actual es un scaffold Flutter mínimo. La estructura descrita en este documento es el estado objetivo y **no está implementada**: todavía no existen las capas, features, repositorios, motor comercial ni dependencias del stack objetivo.

## 2. Decisión arquitectónica resumida

La arquitectura objetivo adopta **Clean Architecture + Feature-First + Repository Pattern + Dependency Injection + offline-first**.

| Decisión | Aplicación arquitectónica |
|---|---|
| Clean Architecture | Separa Presentation, Domain, Data y Core, con dependencias dirigidas hacia el dominio. |
| Feature-First | Organiza el código por funcionalidad; cada feature es una unidad modular con sus capas internas. |
| Repository Pattern | El dominio define contratos y la capa Data implementa el acceso a la persistencia. |
| Dependency Injection | La composición de implementaciones y providers se mantiene separada de la lógica de dominio y de la interfaz. |
| Offline-first | La base de datos local administrada por la aplicación es la fuente de verdad; ninguna función comercial depende de Internet. |

La consecuencia central es que las reglas comerciales se prueban sin Flutter ni base de datos, la persistencia se encapsula detrás de contratos y cada módulo puede evolucionar sin acoplarse a la persistencia o a la presentación de otro módulo.

## 3. Stack autorizado

El stack aprobado en `PROMPT_MAESTRO.MD` §3 y en los criterios de P00-T02 es el siguiente. Las versiones exactas y su compatibilidad mutua se resolverán al instalar las dependencias; este documento no fija versiones.

| Tecnología | Responsabilidad arquitectónica |
|---|---|
| Flutter | Framework de la aplicación Android y base de las capas de presentación. |
| Dart | Lenguaje de implementación de todas las capas. |
| Riverpod | Gestión de estado e inyección de dependencias; composición de providers en `lib/app/` y `presentation/`. |
| Drift | Persistencia relacional local, definición de tablas y acceso tipado a datos. |
| SQLite | Motor de la base de datos embebida administrada por la aplicación. |
| GoRouter | Configuración y navegación centralizada de rutas. |
| Material 3 | Base del sistema visual; la personalización visual se define en `lib/app/theme/`. |
| Freezed | Modelos inmutables, value objects y estados de presentación. |
| json_serializable | Serialización JSON de DTOs y estructuras de intercambio local cuando correspondan. |
| Decimal | Precisión de importes, tasas y cálculos financieros; no se sustituye por `double`. |
| fl_chart | Gráficos y estadísticas, insbesondere en exchange rates y profitability. |
| intl | Formato de fechas, números y valores monetarios. |
| path_provider | Acceso a directorios privados del dispositivo. |
| image_picker | Captura o selección de imágenes de productos y categorías. |
| file_picker | Selección de archivos de respaldo para importación o exportación. |
| share_plus | Exportación y compartición de archivos o información local. |
| flutter_secure_storage | Protección de credenciales o secretos; no almacena datos comerciales generales. |
| flutter_test | Pruebas unitarias, de widgets y de integración desde las primeras etapas. |

### 3.1 Resolvedor de la desviación D-02

**DECISIÓN FORMALIZADA:** Decimal forma parte del stack autorizado aunque no figure en la enumeración abreviada de los criterios de aceptación de P00-T02. Esta decisión resuelve la desviación D-02 registrada en `docs/architecture.md` y aplica `PROMPT_MAESTRO.MD` §3 y §6.1.

Los cálculos de dinero, tasas de cambio y resultados financieros no deben utilizar `double`. El redondeo se realiza únicamente donde lo exija una regla comercial o al presentar información; esa regla se definirá en las tareas de dominio y motor comercial.

### 3.2 Alcance de la autorización

Esta autorización no implica que el stack ya esté instalado. En el scaffold actual solo están presentes Flutter y las dependencias de desarrollo existentes; no se agregaron paquetes ni se fijaron versiones en esta tarea.

`json_serializable` queda incluido por los criterios de aceptación de P00-T02; `PROMPT_MAESTRO.MD` §3 enumera las demás tecnologías de esta tabla.

## 4. Capas arquitectónicas

Las capas se organizan dentro de cada feature, con las adaptaciones técnicas transversales en `lib/core/` y los elementos reutilizables sin lógica de negocio en `lib/shared/`.

| Capa | Responsabilidad | Contenido permitido | Contenido prohibido | Dependencias permitidas |
|---|---|---|---|---|
| Presentation | Interfaz, interacción y adaptación de la respuesta del usuario. | Pages, widgets, providers, controllers o notifiers, estados de presentación y validaciones propias de formularios. | SQL, DAOs, tablas, persistencia, entidades de persistencia y reglas comerciales. | Domain, Riverpod, widgets compartidos y contratos de aplicación expuestos por la app. |
| Domain | Núcleo de negocio y reglas verificables. | Entities, value objects, repository contracts, use cases, business rules y domain services. | Flutter, Riverpod, Drift, SQLite, widgets, DAOs, DTOs y acceso a plataforma. | Dart puro, otros contratos del dominio y núcleo compartido de Domain en Core, siempre sin dependencias de framework o persistencia. |
| Data | Acceso a datos, mapeo y persistencia. | Data sources, Drift DAOs, DTOs, mappers, repository implementations y type converters. | Reglas comerciales en widgets o repositorios; exposición de DAOs a Presentation; escritura directa en tablas de otros módulos. | Repository contracts de Domain, Core/database, Drift/SQLite y adaptadores de plataforma necesarios. |
| Core | Infraestructura compartida y capacidades transversales con responsabilidad definida. | Database, business engine, money, units, backup, storage, errors, logging, constants, utilities y adaptadores técnicos compartidos. | Conocimiento agregado de features, reglas específicas de un módulo o código sin propietario arquitectónico claro. | Dependencias técnicas y núcleo compartido puro; nunca `features/`. |

### 4.1 Reglas duras

- Presentation no accede a SQL, DAOs, tablas, repositorios de Data ni mecanismos de persistencia.
- Domain no depende de Flutter, Riverpod, Drift, SQLite, adaptadores de plataforma ni capas externas.
- Data implementa los contratos de repositorio definidos en Domain; no redefine las reglas del dominio.
- Core no es un «dumping ground»: todo elemento compartido debe tener una responsabilidad técnica o de dominio claramente identificable.
- `core/business_engine/`, `core/money/` y `core/units/` son capacidades compartidas de Dart puro. El dominio puede utilizarlas, pero no pueden importar Flutter, Riverpod, Drift ni features.
- `core/database/`, `core/backup/`, `core/storage/` y adaptadores similares son infraestructura. No son dependencias de Domain.
- Shared no contiene reglas comerciales. La lógica que determina un resultado de negocio pertenece a Domain o al motor comercial.

### 4.2 Dirección de dependencias

| Consumidor | Puede depender de | No puede depender de |
|---|---|---|
| Presentation | Domain, Riverpod, `shared/`, `app/` y adaptadores de UI. | `data/`, Drift, SQLite, DAOs y SQL. |
| Domain | Contratos y tipos del dominio, Dart puro y núcleo compartido sin framework. | Flutter, Riverpod, Drift, SQLite, `presentation/`, `data/` y `app/`. |
| Data | Contratos de Domain, `core/database/`, Drift/SQLite, DTOs, mappers y dependencias técnicas de Core. | `presentation/`, `app/` y capas Data de otras features. |
| Core | Dependencias técnicas y núcleo puro. | `features/` y decisiones de negocio dependientes de una feature. |
| Shared | Flutter, Dart puro y recursos transversales. | `features/`, Domain con reglas de negocio, Data, Drift y DAOs. |
| App | Composición de `core/`, providers globales, router y features. | No debe reemplazar las capas internas de cada feature. |

La regla general es: **las dependencias apuntan hacia contratos y hacia políticas más estables**. La inversión entre Domain y Data se resuelve mediante los repository contracts.

## 5. Organización Feature-First

### 5.1 Árbol recomendado de `lib/`

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   ├── bootstrap.dart
│   ├── router/
│   ├── theme/
│   └── providers/
├── core/
│   ├── database/
│   │   ├── app_database.dart
│   │   ├── database_provider.dart
│   │   ├── tables/
│   │   ├── daos/
│   │   ├── converters/
│   │   └── migrations/
│   ├── business_engine/
│   │   ├── exchange/
│   │   ├── costing/
│   │   ├── pricing/
│   │   ├── competitiveness/
│   │   └── profitability/
│   ├── money/
│   ├── units/
│   ├── backup/
│   ├── storage/
│   ├── errors/
│   ├── logging/
│   ├── constants/
│   └── utils/
├── features/
│   ├── dashboard/
│   ├── products/
│   ├── categories/
│   ├── units/
│   ├── exchange_rates/
│   ├── suppliers/
│   ├── purchases/
│   ├── competitors/
│   ├── pricing/
│   ├── combos/
│   ├── inventory/
│   ├── customers/
│   ├── orders/
│   ├── payments/
│   ├── deliveries/
│   ├── finance/
│   ├── profitability/
│   ├── reports/
│   └── settings/
└── shared/
    ├── components/
    ├── formatters/
    ├── validators/
    ├── extensions/
    └── constants/
```

Este árbol es una convención de destino, no una instrucción de crear directorios vacíos. Se crea cada feature y cada subdirectorio únicamente cuando exista código o una responsabilidad que lo requiere.

### 5.2 Estructura interna de una feature

```text
features/<feature_name>/
├── data/
│   ├── datasources/
│   ├── dto/
│   ├── mappers/
│   └── repositories/
├── domain/
│   ├── entities/
│   ├── repositories/
│   ├── value_objects/
│   └── usecases/
└── presentation/
    ├── pages/
    ├── widgets/
    └── providers/
```

La estructura interna sigue la misma regla: se crean solo las carpetas necesarias. Una feature puede comenzar únicamente con `domain/` y `presentation/` si todavía no requiere persistencia, o con un subconjunto de `data/` mientras no existan DTOs o mappers.

### 5.3 Responsabilidad arquitectónica de los módulos funcionales

La tabla resume la función arquitectónica de cada módulo. Las reglas comerciales detalladas de `PROMPT_MAESTRO.MD` §8 no se reescriben aquí y siguen siendo la fuente autoritativa.

| Feature | Función arquitectónica |
|---|---|
| `dashboard` | Componer una vista de situación general a partir de casos de uso o resúmenes expuestos por otros módulos, sin consultar sus repositorios directamente. |
| `products` | Administrar el catálogo de productos, sus datos de referencia y las operaciones de dominio asociadas. |
| `categories` | Administrar categorías y mantener sus contratos y relaciones con el catálogo. |
| `units` | Administrar el catálogo y configuración de unidades; las conversiones reutilizables permanecen en el núcleo técnico de Core. |
| `exchange_rates` | Registrar y consultar tasas, su historial y conversiones mediante contratos de dominio. |
| `suppliers` | Administrar proveedores y referencias comerciales, exponiendo solo las operaciones requeridas por otros módulos. |
| `purchases` | Modelar compras y su costo histórico; confirmar compras mediante operaciones de dominio, sin escribir directamente en tablas de inventario. |
| `competitors` | Registrar referencias competitivas y compararlas con costos y precios mediante contratos compartidos. |
| `pricing` | Orquestar el recálculo de precios automáticos y su relación con costos, tasas y profitability. |
| `combos` | Modelar composición, disponibilidad, costos y precios de combos sin duplicar el motor comercial. |
| `inventory` | Ser la autoridad sobre existencias y movimientos; exponer operaciones de dominio para entradas, salidas y ajustes. |
| `customers` | Administrar clientes e historial comercial necesario para las operaciones de pedido y profitability. |
| `orders` | Coordinar pedidos, estados, snapshots de precios y composición confirmada. |
| `payments` | Registrar pagos y su relación con pedidos o cuentas pendientes mediante contratos explícitos. |
| `deliveries` | Modelar zonas, entregas y su relación con pedidos sin asumir la propiedad del módulo de pedidos. |
| `finance` | Administrar gastos, caja, movimientos y resultados financieros reales usando costos históricos. |
| `profitability` | Consultar y presentar márgenes y el historial de rentabilidad mediante casos de uso o resúmenes. |
| `reports` | Ejecutar consultas de reporte y composición de exportaciones sin convertirse en una capa de acceso alternativa a Data. |
| `settings` | Administrar configuración transversal de la aplicación y las operaciones de respaldo/restauración que le correspondan. |

## 6. Comunicación entre módulos

### 6.1 Mecanismos permitidos

La comunicación entre features se realiza mediante:

1. **Contratos de dominio:** interfaces propiedad del módulo que define la capacidad y sus tipos de entrada y salida.
2. **Casos de uso:** operaciones de aplicación con intención explícita, idempotencia o transaccionalidad cuando corresponda.
3. **Servicios de aplicación:** coordinación de un flujo que atraviesa varios módulos sin convertirse en un servicio global.

La feature consumidora depende del contrato público del módulo propietario. La implementación concreta permanece en Data o en el módulo propietario.

### 6.2 Prohibiciones

- No importar DAOs de otra feature.
- No consultar ni modificar tablas ajenas directamente.
- No crear dependencias circulares entre features.
- No usar servicios globales que conocen todos los módulos.
- No acceder a la implementación interna de otro módulo cuando existe un contrato de dominio.
- No usar un repositorio de Data como API pública entre features.

### 6.3 Ejemplo: `purchases` ↔ `inventory`

La confirmación de una compra puede requerir actualizar inventario, pero `purchases` no importa el DAO ni escribe la tabla de `inventory`.

Flujo arquitectónico:

```text
purchases/presentation
    → purchases/domain (caso de uso)
        → inventory/domain (contrato de operación de inventario)
            → inventory/data (implementación del repositorio)
```

La dirección se define para evitar ciclos: `purchases` consume un contrato público de `inventory`; `inventory` no conoce `purchases`. La implementación definitiva del contrato, la frontera transaccional y la formulación exacta del caso de uso quedan abiertas para P00-T03 y P00-T04.

## 7. Límites de Core y Shared

### 7.1 Core

Core contiene capacidades transversales con una responsabilidad definida:

| Área | Responsabilidad |
|---|---|
| `database/` | Instancia única de la base, tablas, DAOs, converters y migraciones. |
| `business_engine/` | Cálculos comerciales compartidos: exchange, costing, pricing, competitiveness y profitability. |
| `money/` | Representación y operaciones monetarias con precisión decimal. |
| `units/` | Normalización y conversiones dentro de familias de unidades. |
| `backup/` | Creación, validación, exportación y restauración de respaldos. |
| `storage/` | Acceso a almacenamiento local y directorios privados. |
| `errors/` | Taxonomía y traducción controlada de errores. |
| `logging/` | Registro técnico sin datos sensibles ni secretos. |
| `constants/` | Constantes técnicas transversales. |
| `utils/` | Utilidades generales sin lógica de negocio. |

`core/business_engine/` no pertenece a una feature concreta, pero sus funciones se invocan desde casos de uso del dominio y permanecen independientes del framework.

Core no importa `features/`. Los detalles ejecutables de Core, Shared y enforcement de límites se definirán en P00-T06.

### 7.2 Shared

Shared contiene elementos transversales de presentación y apoyo:

- Componentes visuales reutilizables.
- Formatters de fechas, números y monedas.
- Validadores de entrada sin reglas comerciales.
- Extensions de tipos de uso general.
- Constantes transversales de presentación.

Shared no importa features ni contiene DAOs, cálculos comerciales, entidades de negocio o decisiones de módulo.

### 7.3 Regla de extracción

No se precrean todos los componentes ni formatters posibles. Se extrae a Shared únicamente cuando exista repetición real, una responsabilidad estable y ausencia de lógica de negocio. Una primera implementación puede permanecer dentro de la feature hasta que la repetición justifique el movimiento.

## 8. Feature skeleton e imports permitidos

### 8.1 Skeleton recomendado

```text
features/<feature_name>/
├── data/
│   └── repositories/
├── domain/
│   ├── repositories/
│   └── usecases/
└── presentation/
    ├── pages/
    └── providers/
```

Los nombres de archivos y clases concretos se definirán al implementar cada feature. El skeleton no presupone entidades, tablas ni reglas que pertenecen a P00-T03.

### 8.2 Importaciones a nivel de directorio

| Ubicación | Importación permitida | Importación prohibida |
|---|---|---|
| `features/<feature>/presentation/` | Contratos o use cases de `features/<feature>/domain/`; providers de Riverpod; `shared/`; `app/`. | Cualquier archivo de `features/<feature>/data/`, Drift, SQLite, SQL o DAOs. |
| `features/<feature>/domain/` | Otros elementos de `features/<feature>/domain/`; núcleo puro de Core, como `money`, `units` o `business_engine`. | Flutter, Riverpod, Drift, SQLite, `presentation/`, `data/` o `app/`. |
| `features/<feature>/data/` | Repository contracts de `features/<feature>/domain/`; `core/database/`; DTOs, mappers y datasources propios. | `presentation/`, `app/` o `data/` de otra feature. |
| `features/<feature>/presentation/` | Contrato público de `features/<other_feature>/domain/`, únicamente cuando ese contrato sea la integración aprobada. | `features/<other_feature>/data/`, DAO, mapper o repositorio de otra feature. |
| `core/` | Dependencias técnicas, núcleo puro y `shared/` cuando corresponda. | Cualquier archivo bajo `features/`. |
| `shared/` | Flutter, Dart puro y dependencias transversales. | `features/`, `data/`, Drift, DAOs o reglas comerciales. |

Un import entre features no se considera válido solo porque compile: debe representar una integración de dominio aprobada, tener un contrato explícito y no crear un ciclo.

## 9. Reglas offline-first e integridad histórica

Estas reglas condicionan las decisiones de arquitectura y persistencia:

1. **Una única base local:** la aplicación administra una única instancia de Drift/SQLite, ubicada en el directorio privado de Android y utilizada como fuente de verdad.
2. **Sin dependencia de Internet:** no se implementan backend, Firebase, Supabase, APIs remotas, sincronización en la nube ni servicios externos para cálculos comerciales.
3. **Operaciones transaccionales:** una operación que afecte varias entidades se ejecuta en una misma transacción; si una parte falla, se revierte el conjunto.
4. **Migraciones no destructivas:** las actualizaciones conservan los datos existentes y no recrean ni eliminan la base completa.
5. **Integridad referencial:** el esquema que se defina en P00-T04 deberá modelar claves primarias UUID, claves foráneas, restricciones y timestamps.
6. **Snapshots históricos inmutables:** las tasas aplicadas, costos de adquisición, precios de pedidos confirmados, composición confirmada y costos usados para ganancias reales no se alteran cuando cambia la información vigente.
7. **Historial auditable:** los movimientos y documentos conservan la referencia de su origen y permiten reconstruir la historia relevante.
8. **Respaldo consistente:** las copias deben representar un estado íntegro de la base y su historial, sin depender de una copia incompleta de archivos con operaciones pendientes.

### 9.1 Consecuencias arquitectónicas

- Los repositorios de Domain expresan operaciones, no consultas SQL.
- Los casos de uso pueden requerir una frontera transaccional única sobre varias operaciones.
- Los modelos históricos se separan de los modelos de valor vigente.
- Los cálculos de Domain no requieren una base abierta para ser verificados.
- La arquitectura no incorpora adaptadores de red obligatorios ni sincronización remota.

## 10. Decisiones y consecuencias arquitectónicas

| Decisión | Consecuencia favorable | Consecuencia que debe respetarse |
|---|---|---|
| Riverpod para estado e inyección de dependencias | Los casos de uso, repositorios y providers se componen de forma explícita y reemplazable. | La composición de dependencias se mantiene en `app/` y `presentation/`; Domain no importa Riverpod. |
| GoRouter para navegación | Las rutas y la jerarquía de navegación tienen una fuente central. | Las features no crean un sistema de navegación paralelo; la definición detallada de rutas queda en P00-T05. |
| Drift/SQLite como fuente local de verdad | La persistencia es relacional, local, transaccional y verificable. | Data encapsula Drift; Presentation y otros módulos no consultan DAOs ni tablas. |
| Dominio testeable sin Flutter ni base de datos | Las reglas comerciales se prueban con casos límite sin UI ni I/O. | Domain permanece puro; la estrategia completa de pruebas se define en P00-T07. |
| Feature-first | Cada módulo puede implementarse, probarse y modificarse con un radio de impacto acotado. | Las features se comunican mediante contratos y no se crea un servicio global con conocimiento de todas ellas. |
| Repository Pattern | La persistencia puede sustituirse por dobles en pruebas y no invade el dominio. | Los contratos pertenecen a Domain y las implementaciones a Data. |
| Offline-first | La operación y la auditoría no dependen de conectividad ni de servicios remotos. | Ninguna regla comercial esencial requiere Internet. |
| Core y Shared con límites explícitos | Se evita duplicación sin convertir la aplicación en un conjunto de globales. | Solo se extrae repetición real y cada elemento tiene una responsabilidad definida. |

## 11. Checklist normativo

Antes de aprobar una implementación que afecte la arquitectura objetivo, se debe verificar:

- [ ] Cada feature mantiene Presentation, Domain y Data separados según su necesidad real.
- [ ] Presentation no importa SQL, Drift, DAOs, datasources ni repositorios de Data.
- [ ] Domain no importa Flutter, Riverpod, Drift, SQLite ni `app/`.
- [ ] Data implementa contratos definidos en Domain.
- [ ] Las features se comunican mediante contratos, casos de uso o servicios de aplicación, nunca mediante DAOs ajenos.
- [ ] No existen dependencias circulares ni servicios globales con conocimiento de todos los módulos.
- [ ] Core y Shared no contienen lógica de negocio ni conocimiento agregado de features.
- [ ] Solo se crean carpetas y componentes compartidos que respondan a una necesidad real.
- [ ] Los importes y cálculos financieros no usan `double`.
- [ ] Las operaciones multi-entidad preservan atomicidad e historial.
- [ ] Las migraciones y snapshots históricos preservan la información existente.
- [ ] Ninguna funcionalidad comercial depende de Internet.
- [ ] El dominio y el motor comercial pueden probarse sin iniciar Flutter ni abrir la base de datos.

Este checklist es normativo para P00-T02. Los criterios verificables de prueba, enforcement y aprobación se detallarán en P00-T07 y P00-T08.

## 12. Trazabilidad de aceptación

| Criterio de aceptación de P00-T02 | Secciones de este documento | Referencia en `PROMPT_MAESTRO.MD` |
|---|---|---|
| Documentar la separación Presentation, Domain, Data y Core. | Secciones 4, 5, 7 y 8. | §4.1, §4.2, §6.4 y §15, Fase 2. |
| Definir la organización Feature-First y las responsabilidades de cada módulo funcional. | Secciones 5 y 6. | §4.2, §4.3, §8 y §15, Fases 3–8. |
| Establecer reglas de dependencia: Presentation no accede directamente a la persistencia y Domain no depende de Flutter ni de Drift. | Secciones 4.1, 4.2, 6.2 y 8.2. | §2, §4.1, §4.3 y §5. |
| Documentar el stack acordado: Flutter/Dart, Riverpod, Drift/SQLite, GoRouter, Freezed y json_serializable. | Sección 3; las responsabilidades adicionales y la resolución D-02 se detallan en 3.1–3.2. | §3, §6.1 y §15, Fase 2. |

## 13. Alcance futuro y decisiones abiertas

Esta sección evita confundir la formalización de la dirección arquitectónica con el diseño completo que todavía no ha sido aprobado.

| Tarea futura | Diseño que permanece abierto |
|---|---|
| P00-T03 | Modelo de dominio: entidades, agregados, value objects, invariantes, contratos de repositorios y límites entre módulos. |
| P00-T04 | Esquema y modelo entidad-relación, tablas Drift, restricciones, migraciones versionadas, representación decimal persistente y estrategia de respaldos. |
| P00-T05 | Providers y composición concreta de Riverpod, flujo de datos, rutas de GoRouter y estados de interfaz. |
| P00-T06 | Detalle de los límites y nombres de Core/Shared, convenciones de componentes, modularidad y enforcement de dependencias. |
| P00-T07 | Estrategia completa de pruebas unitarias, de repositorios, persistencia, migraciones, integración, widgets y operación offline. |
| P00-T08 | Registro de decisiones arquitectónicas, alternativas descartadas, comparación final con el estado actual, criterios de entrada y aprobación formal del diseño. |

**DECISIÓN FORMALIZADA:** Clean Architecture, Feature-First, Repository Pattern, Dependency Injection, offline-first, el stack de la sección 3 y las reglas de dependencia de la sección 4 constituyen la dirección obligatoria para el diseño posterior.

**ABIERTO:** este documento no aprueba por sí mismo el modelo de dominio, el esquema de datos, la implementación de Riverpod o GoRouter, los límites detallados de Core/Shared, la estrategia de pruebas ni el ADR final. Esas decisiones pertenecen a P00-T03..P00-T08 y deben resolverse antes de iniciar la implementación funcional.
