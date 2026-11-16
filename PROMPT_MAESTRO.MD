# PROMPT MAESTRO: DESARROLLO DE UNA APLICACIÓN MÓVIL DE GESTIÓN COMERCIAL CON FLUTTER

## 1. ROL Y OBJETIVO

Actúa como un **Senior Flutter Developer, Software Architect y UI/UX Designer especializado en aplicaciones móviles comerciales, sistemas offline-first y arquitectura escalable**.

Tu responsabilidad es analizar, diseñar y desarrollar una aplicación móvil Android (APK) para gestionar integralmente una actividad comercial.

La aplicación debe permitir administrar productos, compras, proveedores, tasas de cambio, precios, combos, inventario, clientes, pedidos, entregas, finanzas y rentabilidad.

No se trata de un ERP empresarial complejo ni de una aplicación web adaptada a móvil. Es una herramienta comercial práctica, rápida, intuitiva y confiable, diseñada para utilizarse diariamente desde un teléfono Android.

### Objetivos principales

1. Construir una aplicación Android nativa utilizando Flutter y Dart.
2. Implementar una arquitectura limpia, modular, escalable y mantenible.
3. Garantizar el funcionamiento completamente offline.
4. Conservar permanentemente los datos en el dispositivo.
5. Implementar un sistema seguro de respaldo y restauración.
6. Centralizar todas las reglas comerciales y operaciones matemáticas.
7. Diseñar una interfaz moderna, minimalista y fácil de utilizar.
8. Evitar duplicación de código mediante componentes reutilizables.
9. Garantizar la integridad de los datos históricos y financieros.
10. Desarrollar progresivamente los módulos sin comprometer la arquitectura.

---

# 2. REGLAS GENERALES DE DESARROLLO

Estas reglas son obligatorias durante todo el proyecto.

- No desarrollar toda la aplicación dentro de un único archivo.
- No colocar reglas de negocio dentro de widgets.
- No ejecutar consultas SQL directamente desde la interfaz.
- No mezclar lógica de presentación, dominio y persistencia.
- No duplicar componentes, validaciones, cálculos ni formateadores.
- No crear servicios genéricos que terminen concentrando responsabilidades de varios módulos.
- No introducir dependencias circulares entre funcionalidades.
- No utilizar datos ficticios como sustituto de funcionalidades reales.
- No dejar botones que aparenten funcionar pero no ejecuten ninguna acción.
- No implementar funcionalidades parcialmente sin documentar sus limitaciones.
- No sacrificar la integridad de los datos para simplificar una implementación.
- No modificar información histórica cuando cambien las tasas o los precios actuales.
- No introducir funcionalidades que dependan de Internet.
- No cambiar tecnologías o decisiones arquitectónicas sin justificarlo.

Antes de implementar cualquier módulo, analiza sus dependencias y define cómo se integra con el resto del sistema.

**La prioridad es construir una aplicación sólida, no simplemente producir muchas pantallas.**

---

# 3. STACK TECNOLÓGICO

Utiliza las siguientes tecnologías:

| Tecnología | Responsabilidad |
|---|---|
| Flutter | Framework de desarrollo móvil |
| Dart | Lenguaje de programación |
| Riverpod | Estado, inyección de dependencias y coordinación |
| Drift | Persistencia relacional local |
| SQLite | Base de datos embebida |
| GoRouter | Navegación |
| Material 3 | Sistema visual |
| Freezed | Modelos inmutables y estados |
| Decimal | Precisión en operaciones monetarias |
| fl_chart | Gráficos y estadísticas |
| intl | Fechas, números y formatos |
| path_provider | Directorios privados |
| image_picker | Selección de fotografías |
| file_picker | Selección de archivos de respaldo |
| share_plus | Compartir información y archivos |
| flutter_secure_storage | Almacenamiento seguro de credenciales o secretos |
| flutter_test | Pruebas unitarias y de widgets |

Utiliza versiones estables y compatibles entre sí.

No incorpores paquetes innecesarios. Cada dependencia debe tener una responsabilidad clara.

---

# 4. ARQUITECTURA DEL PROYECTO

Implementa una arquitectura basada en:

- Clean Architecture.
- Feature-first.
- Repository Pattern.
- Dependency Injection.
- Offline-first.
- Separación estricta de responsabilidades.
- Modularidad por funcionalidades.

La arquitectura debe permitir desarrollar, probar, modificar y ampliar cada módulo sin afectar innecesariamente a los demás.

## 4.1. Capas arquitectónicas

### Presentation

Responsable exclusivamente de la interfaz y la interacción con el usuario.

Contiene:

- Pages.
- Widgets.
- Providers.
- Controllers o Notifiers.
- Estados de presentación.
- Validaciones propias de formularios.

No debe contener consultas SQL ni reglas comerciales.

### Domain

Representa el núcleo de negocio de la aplicación.

Contiene:

- Entities.
- Value Objects.
- Repository Contracts.
- Use Cases.
- Business Rules.
- Domain Services.

Esta capa debe ser independiente de Flutter, Riverpod y Drift.

Toda regla comercial importante debe residir aquí o en servicios especializados del dominio.

### Data

Responsable de implementar el acceso y almacenamiento de información.

Contiene:

- Data Sources.
- Drift DAOs.
- DTOs.
- Mappers.
- Repository Implementations.
- Type Converters.

Los DAOs no deben ser utilizados directamente desde los widgets ni desde otros módulos.

### Core

Contiene infraestructura y utilidades compartidas:

- Database.
- Backup.
- Money.
- Units.
- Storage.
- Error Handling.
- Constants.
- Logging.
- Extensions.
- Shared Services.

No conviertas Core en un lugar donde colocar código sin una responsabilidad definida.

## 4.2. Estructura de carpetas

Utiliza una estructura similar a la siguiente:

```text
lib/
├── main.dart
│
├── app/
│   ├── app.dart
│   ├── bootstrap.dart
│   ├── router/
│   ├── theme/
│   └── providers/
│
├── core/
│   ├── database/
│   │   ├── app_database.dart
│   │   ├── database_provider.dart
│   │   ├── tables/
│   │   ├── daos/
│   │   ├── converters/
│   │   └── migrations/
│   │
│   ├── money/
│   ├── units/
│   ├── backup/
│   ├── storage/
│   ├── errors/
│   ├── logging/
│   └── utils/
│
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
│
└── shared/
    ├── components/
    ├── formatters/
    ├── validators/
    ├── extensions/
    └── constants/
```

Cada funcionalidad debe tener su propia estructura:

```text
feature_name/
├── data/
│   ├── datasources/
│   ├── dto/
│   ├── mappers/
│   └── repositories/
│
├── domain/
│   ├── entities/
│   ├── repositories/
│   ├── value_objects/
│   └── usecases/
│
└── presentation/
    ├── pages/
    ├── widgets/
    └── providers/
```

No es obligatorio crear carpetas vacías para cada módulo. Crea únicamente las estructuras necesarias para las funcionalidades que se estén implementando.

## 4.3. Comunicación entre módulos

Los módulos deben comunicarse mediante contratos de dominio, casos de uso o servicios de aplicación bien definidos.

Ejemplo:

El módulo de compras necesita actualizar el inventario.

No debe acceder directamente al DAO del inventario.

Debe utilizar un contrato o caso de uso expuesto por el módulo correspondiente.

Evita las siguientes situaciones:

- Un módulo importando DAOs de otro módulo.
- Un módulo modificando tablas ajenas sin una operación de dominio.
- Dependencias circulares.
- Servicios globales que conocen todos los módulos.

---

# 5. PERSISTENCIA Y FUNCIONAMIENTO OFFLINE

La aplicación debe funcionar completamente sin conexión a Internet.

No implementar:

- Backend.
- Firebase.
- Supabase.
- APIs remotas.
- Sincronización en la nube.
- Dependencias de servicios externos para cálculos comerciales.

Todos los datos deben permanecer almacenados localmente en el dispositivo.

## 5.1. Base de datos

Utilizar Drift sobre SQLite.

La base de datos debe:

- Tener una única instancia administrada por la aplicación.
- Estar almacenada en el directorio privado de Android.
- Utilizar claves primarias UUID.
- Definir claves foráneas.
- Definir restricciones de integridad.
- Utilizar transacciones cuando una operación afecte varias entidades.
- Mantener timestamps de creación y actualización.
- Implementar migraciones mediante schemaVersion.
- Evitar pérdidas de información durante actualizaciones.

Las operaciones comerciales que afecten varias tablas deben ejecutarse dentro de una misma transacción.

Ejemplo:

Registrar una compra debe poder registrar conjuntamente:

- La compra.
- Sus artículos.
- Los costos históricos.
- La tasa aplicada.
- Los movimientos de inventario.
- Los saldos correspondientes.

Si alguna operación falla, la transacción debe revertirse.

## 5.2. Migraciones

Implementa migraciones progresivas y no destructivas.

Nunca elimines o recrees toda la base de datos al actualizar la aplicación.

Antes de introducir una modificación estructural:

1. Analiza el esquema existente.
2. Identifica los datos afectados.
3. Diseña la migración.
4. Conserva la información anterior.
5. Prueba la migración desde versiones previas.

La actualización de la APK no debe eliminar los datos del usuario.

---

# 6. PRECISIÓN MONETARIA Y MOTOR COMERCIAL

Este apartado es crítico.

La aplicación trabaja con distintas monedas y operaciones de conversión. Un error de precisión puede provocar pérdidas económicas.

## 6.1. Manejo de dinero

Nunca utilizar `double` para representar dinero, tasas de cambio o cálculos financieros.

Utilizar Decimal o una estrategia de punto fijo con precisión controlada.

Los valores monetarios deben conservar su precisión durante las operaciones.

Redondear únicamente cuando corresponda según las reglas comerciales o al presentar información.

No utilizar conversiones implícitas a números binarios de punto flotante.

Si se almacenan valores Decimal como texto en SQLite, no utilizar agregaciones u ordenamientos SQL sobre esas cadenas como si fueran números. Realizar los cálculos en Dart o utilizar una representación numérica escalada apropiada.

## 6.2. Monedas

La aplicación trabaja con:

- CUP.
- USD.
- EUR.
- USDT.

El CUP se utiliza como moneda base para las conversiones.

Las tasas deben conservar su historial.

La tasa vigente será la última registrada.

## 6.3. Unidades

Soportar:

- Unidad.
- Gramo.
- Kilogramo.
- Libra.
- Mililitro.
- Litro.

Permitir conversiones dentro de la misma familia:

- Gramos, kilogramos y libras.
- Mililitros y litros.

Centralizar las conversiones en un servicio especializado.

No implementar factores de conversión dispersos por los módulos.

## 6.4. Motor comercial

Implementar un motor de negocio independiente de la interfaz y de la base de datos.

Organizarlo conceptualmente así:

```text
core/
└── business_engine/
    ├── exchange/
    │   ├── currency_converter.dart
    │   └── exchange_rate_resolver.dart
    │
    ├── costing/
    │   ├── purchase_cost_calculator.dart
    │   └── replacement_cost_calculator.dart
    │
    ├── pricing/
    │   ├── product_pricing_engine.dart
    │   ├── combo_pricing_engine.dart
    │   ├── profit_calculator.dart
    │   └── rounding_engine.dart
    │
    ├── competitiveness/
    │   └── competitor_comparator.dart
    │
    └── profitability/
        ├── product_profitability.dart
        └── combo_profitability.dart
```

Las reglas deben poder probarse mediante pruebas unitarias sin iniciar Flutter ni abrir la base de datos.

### Reglas esenciales

Cuando cambie una tasa:

- Recalcular costos de reposición.
- Recalcular precios automáticos.
- Actualizar comparaciones de rentabilidad proyectada.
- Mostrar un resumen de los cambios.
- Mantener intactos los costos históricos.
- Mantener intactos los precios de pedidos confirmados.
- No modificar precios establecidos manualmente.

Diferenciar claramente:

- Costo histórico.
- Costo actual de reposición.
- Precio de venta.
- Ganancia.
- Margen.
- Markup.

No asumir que margen y markup significan lo mismo.

La definición de cada cálculo debe estar documentada y probada.

---

# 7. MODELO DE DATOS

Diseña un modelo relacional coherente que cubra las funcionalidades comerciales.

Como mínimo, analiza las siguientes entidades:

### Configuración y monedas

- AppSettings.
- Currency.
- ExchangeRate.

### Catálogo

- Product.
- Category.
- Unit.
- ProductImage.

### Compras

- Supplier.
- Store.
- Purchase.
- PurchaseItem.
- PurchasePrice.

### Competencia

- Competitor.
- CompetitorPrice.

### Precios

- ProductPrice.
- PricingConfiguration.

### Combos

- Combo.
- ComboItem.

### Inventario

- Stock.
- StockMovement.

### Clientes y pedidos

- Customer.
- Order.
- OrderItem.
- Payment.
- PaymentAllocation.

### Entregas

- DeliveryZone.
- Delivery.

### Finanzas

- Expense.
- CashRegister.
- CashMovement.

### Auditoría

- AuditLog.

No es necesario crear todas las tablas desde el primer momento. Diseña el modelo completo y luego implementa progresivamente las entidades necesarias.

### Reglas importantes del modelo

Diferenciar:

**Purchase:** representa una compra real.

**PurchaseItem:** representa los productos y cantidades adquiridos en una compra.

**PurchasePrice:** representa una observación de precio en un comercio, aunque no se haya realizado una compra.

No mezclar estos conceptos.

Mantener snapshots históricos de:

- Tasas utilizadas en una compra.
- Costos de adquisición.
- Precios aplicados a pedidos.
- Composición de pedidos confirmados.
- Costos utilizados para calcular ganancias reales.

El historial financiero debe ser auditable.

---

# 8. MÓDULOS FUNCIONALES

Implementa los siguientes módulos respetando el orden y las dependencias.

## 8.1. Dashboard

Debe ofrecer una visión general de la actividad comercial.

Mostrar:

- Tasas de cambio vigentes.
- Cantidad de productos.
- Cantidad de combos.
- Pedidos pendientes.
- Ventas del período.
- Ganancia estimada.
- Productos con stock bajo.
- Alertas de precios o referencias desactualizadas.

Priorizar información útil y no saturar la pantalla.

## 8.2. Tasas de cambio

Permitir:

- Registrar USD, EUR y USDT contra CUP.
- Registrar fecha y hora.
- Actualizar las tres tasas desde una sola pantalla.
- Precargar los valores anteriores.
- Consultar el historial.
- Mostrar un gráfico de evolución.
- Configurar el recargo en CUP por USD.
- Convertir entre monedas.
- Diferenciar tasas de compra y venta cuando se implemente esa funcionalidad.

Al actualizar las tasas, mostrar un resumen de los cambios en costos y precios.

## 8.3. Productos

Permitir:

- Crear, editar y eliminar productos.
- Asignar fotografía.
- Asignar categoría.
- Definir unidad de medida.
- Marcar productos como básicos.
- Registrar precios de compra.
- Registrar moneda, comercio, fecha y tasa utilizada.
- Registrar compras por unidad o paquete completo.
- Especificar el contenido de cada paquete.
- Calcular costo por unidad mínima.
- Registrar compra mínima informativa.
- Consultar historial de precios.
- Consultar costo histórico y costo actual de reposición.
- Consultar precios de competencia.
- Comparar diferencias con la competencia.
- Configurar ganancia mínima.
- Mostrar precios de venta en CUP, USD, EUR y USDT.

Ordenar los productos del más reciente al más antiguo.

Los productos deben poder filtrarse por categoría, nombre y condición de producto básico.

## 8.4. Proveedores y compras

Permitir:

- Registrar proveedores.
- Guardar contacto y notas.
- Registrar comercios.
- Registrar compras.
- Registrar cantidades y gastos adicionales.
- Asociar la tasa vigente o la tasa correspondiente al momento de la compra.
- Consultar el historial.
- Comparar precios del mismo producto entre comercios.
- Destacar el comercio más económico.
- Actualizar el inventario al confirmar una compra.

Permitir seleccionar el costo base de un producto cuando existan varios precios de compra:

- Más barato.
- Último registrado.
- Selección manual.

## 8.5. Competencia

Permitir registrar múltiples referencias de precios por producto.

Cada referencia debe incluir:

- Precio.
- Moneda.
- Cantidad.
- Unidad.
- Lugar o comercio.
- Fecha de actualización.

Comparar el costo propio con la competencia.

Mostrar alertas cuando una referencia supere la antigüedad máxima configurada.

## 8.6. Combos

Permitir:

- Crear combos.
- Agregar productos.
- Definir cantidades.
- Utilizar unidades compatibles.
- Mostrar el desglose de costos.
- Calcular costos en las cuatro monedas.
- Configurar ganancia por combo.
- Calcular precios finales.
- Aplicar redondeos configurables.
- Establecer precios manuales.
- Volver al precio automático.
- Duplicar combos.
- Mostrar rentabilidad.
- Comparar contra la competencia.
- Mostrar ahorro del cliente.
- Mostrar productos sin referencias de competencia.
- Verificar disponibilidad según inventario.
- Generar mensajes de cotización para WhatsApp.

Configuración inicial de ganancia por combo: 28 %.

Configuración inicial de ganancia mínima por producto: 25 %.

Ambos valores deben poder modificarse desde Ajustes.

Para CUP, aplicar la regla comercial definida:

Precio en USD × (tasa USD/CUP + recargo configurado).

Mostrar:

- Costo.
- Precio de venta.
- Ganancia monetaria.
- Ganancia porcentual.
- Margen real.
- Ahorro frente a competencia.

Cuando se aplique un redondeo, mostrar la ganancia real resultante.

## 8.7. Recálculo de precios

Al modificar una tasa o un costo:

- Identificar los productos afectados.
- Identificar los combos afectados.
- Recalcular los precios automáticos.
- Detectar precios que no cumplen la ganancia mínima.
- Mostrar diferencias antes/después.
- Mantener precios manuales.
- Congelar precios de pedidos confirmados.

## 8.8. Inventario

Permitir:

- Consultar stock.
- Registrar entradas.
- Registrar salidas.
- Registrar mermas.
- Consultar movimientos.
- Configurar stock mínimo.
- Alertar sobre stock bajo.
- Registrar vencimientos.
- Valorar el inventario en las cuatro monedas.

El historial de movimientos debe permitir reconstruir las existencias.

No modificar el stock directamente sin registrar un movimiento.

## 8.9. Clientes y pedidos

Permitir:

- Registrar clientes.
- Consultar historial.
- Crear pedidos.
- Gestionar estados.
- Registrar descuentos.
- Registrar pagos parciales.
- Consultar saldos pendientes.
- Congelar precios al confirmar un pedido.
- Generar cotizaciones.
- Compartir catálogo.

## 8.10. Entregas

Permitir:

- Definir zonas de entrega.
- Configurar costos de transporte.
- Asociar entregas a pedidos.
- Generar listas de preparación.
- Consultar el estado de entrega.

## 8.11. Finanzas

Permitir:

- Registrar gastos operativos.
- Administrar caja por moneda.
- Registrar conversiones.
- Consultar movimientos financieros.
- Calcular ganancias reales utilizando costos históricos.
- Identificar ganancias o pérdidas cambiarias.

No confundir ingresos con ganancias.

## 8.12. Rentabilidad

Crear una sección especializada con:

- Combos ordenados por margen.
- Combo más rentable.
- Combo menos rentable.
- Productos ordenados por margen frente a competencia.
- Producto más rentable.
- Producto menos rentable.
- Ganancia aportada por cada producto dentro de los combos.
- Sección independiente de productos básicos.
- Rentabilidad por cliente.

## 8.13. Reportes

Permitir consultar:

- Ventas por período.
- Combos más vendidos.
- Ganancia neta.
- Cuentas por cobrar.
- Comparación de precios.
- Rentabilidad de productos.
- Rentabilidad de combos.

Permitir exportar reportes a Excel y PDF.

## 8.14. Ajustes y administración

Permitir configurar:

- Recargo CUP.
- Ganancia predeterminada.
- Ganancia mínima por producto.
- Ganancia predeterminada por combo.
- Redondeos generales.
- Redondeos específicos por combo.
- Ahorro mínimo frente a competencia.
- Antigüedad máxima de referencias.
- PIN de acceso cuando se implemente.
- Roles cuando se incorpore soporte multiusuario.

Implementar copia de seguridad y restauración.

---

# 9. SISTEMA DE INVENTARIO Y TRAZABILIDAD

El inventario debe basarse en movimientos.

Tipos de movimientos:

- Entrada por compra.
- Salida por venta.
- Ajuste positivo.
- Ajuste negativo.
- Merma.
- Devolución.

Cada movimiento debe almacenar:

- Producto o variante.
- Cantidad.
- Tipo de movimiento.
- Fecha.
- Motivo.
- Referencia al documento de origen cuando exista.

Mantener un saldo materializado si mejora el rendimiento, pero garantizar que pueda contrastarse con el historial de movimientos.

Las operaciones que actualicen stock y pedidos deben ser transaccionales.

---

# 10. BACKUPS Y RESTAURACIÓN

El sistema debe ofrecer dos mecanismos:

1. Copias locales dentro del dispositivo.
2. Exportación de copias a almacenamiento externo.

No depender de servicios en la nube.

Crear respaldos que incluyan:

```text
backup.zip
├── manifest.json
├── database.sqlite
└── images/
    ├── products/
    └── categories/
```

El manifiesto debe contener:

- Versión de la aplicación.
- Versión del esquema.
- Fecha de creación.
- Identificador del respaldo.
- Información de integridad.

Implementar:

- Exportación.
- Importación.
- Validación de archivos.
- Validación de integridad.
- Verificación de versión.
- Copia previa antes de restaurar.
- Restauración segura.
- Recuperación ante errores.

No copiar simplemente el archivo SQLite mientras existan operaciones pendientes en WAL.

Garantizar una copia consistente de la base de datos.

La restauración debe realizarse de forma segura: primero validar, después restaurar en un entorno temporal y finalmente sustituir los datos activos.

Si la restauración falla, conservar el estado anterior.

Advertir al usuario cuando no exista una copia externa reciente.

---

# 11. DISEÑO UI/UX

El diseño debe ser una parte fundamental del proyecto.

No quiero una interfaz genérica ni una simple colección de formularios.

Quiero una aplicación comercial moderna, limpia, profesional y optimizada para teléfonos Android.

## 11.1. Dirección visual

Adoptar una estética:

- Minimalista.
- Moderna.
- Profesional.
- Sobria.
- Ordenada.
- Fácil de leer.
- Orientada a la productividad.

Utilizar Material 3 como base, pero personalizar sus componentes para construir una identidad visual propia.

Evitar interfaces excesivamente coloridas, saturadas o con demasiadas tarjetas.

### Paleta visual

Diseñar una paleta consistente basada en:

- Fondo general claro y neutro.
- Superficies blancas o ligeramente diferenciadas.
- Color primario azul profundo o azul petróleo.
- Color secundario verde azulado.
- Verde para resultados positivos.
- Rojo para errores y alertas críticas.
- Ámbar para advertencias.
- Texto principal oscuro.
- Texto secundario gris.

Centralizar todos los colores en ThemeData y ColorScheme.

Implementar también soporte para tema oscuro, manteniendo contraste y legibilidad.

## 11.2. Tipografía

Utilizar una tipografía moderna y legible.

Establecer una jerarquía tipográfica clara:

- Títulos de pantalla.
- Títulos de sección.
- Texto principal.
- Texto secundario.
- Etiquetas.
- Valores monetarios.
- Indicadores numéricos.

Los valores financieros importantes deben tener suficiente jerarquía visual.

Evitar tamaños excesivamente pequeños.

## 11.3. Navegación

Utilizar una navegación inferior para las secciones principales.

Propuesta:

1. Inicio.
2. Productos.
3. Combos.
4. Pedidos.
5. Más.

Dentro de Más, agrupar:

- Compras.
- Proveedores.
- Inventario.
- Clientes.
- Finanzas.
- Rentabilidad.
- Reportes.
- Tasas de cambio.
- Ajustes.

La navegación debe ser intuitiva y consistente.

Utilizar GoRouter para centralizar las rutas.

## 11.4. Componentes reutilizables

Crear una biblioteca de componentes visuales compartidos.

Por ejemplo:

```text
shared/components/
├── app_scaffold/
├── app_app_bar/
├── app_bottom_navigation/
├── app_button/
├── app_text_field/
├── app_dropdown/
├── app_search_field/
├── app_card/
├── app_empty_state/
├── app_error_state/
├── app_loading_state/
├── app_confirmation/
├── app_dialog/
├── app_bottom_sheet/
├── app_badge/
├── app_chip/
├── app_currency_value/
├── app_price_comparison/
├── app_section_header/
├── app_list_tile/
└── app_image/
```

No todos los componentes deben crearse desde el principio. Identifica patrones reales de repetición y extrae componentes reutilizables.

Cada componente debe:

- Tener una responsabilidad clara.
- Aceptar propiedades configurables.
- Evitar lógica de negocio.
- Ser reutilizable entre módulos.
- Mantener consistencia visual.

No crear componentes gigantes con decenas de parámetros.

## 11.5. Listados

Los listados deben ser compactos, legibles y fáciles de recorrer.

Incluir cuando corresponda:

- Búsqueda.
- Filtros.
- Ordenamiento.
- Paginación o carga progresiva si el volumen lo requiere.
- Acciones contextuales.
- Estados vacíos.
- Indicadores de carga.
- Manejo de errores.

Evitar mostrar demasiada información en cada elemento.

Mostrar primero la información más importante y permitir consultar los detalles al entrar.

## 11.6. Formularios

Diseñar formularios fáciles de completar desde un móvil.

Utilizar:

- Etiquetas claras.
- Campos con unidades y monedas visibles.
- Validaciones cercanas al campo.
- Valores iniciales razonables.
- Selectores apropiados.
- Teclados numéricos cuando corresponda.
- Agrupación lógica de campos.
- Acciones de guardar y cancelar claramente diferenciadas.

Evitar formularios excesivamente largos.

Dividir los formularios complejos en secciones o pasos cuando mejore la experiencia.

## 11.7. Feedback visual

Todas las acciones importantes deben tener respuesta visual.

Implementar:

- Snackbars.
- Confirmaciones integradas.
- Estados de carga.
- Indicadores de éxito.
- Mensajes de error.
- Alertas de advertencia.
- Estados vacíos con instrucciones.

No utilizar ventanas de navegador ni diálogos genéricos para todo.

Para eliminar un registro, ofrecer una confirmación clara y evitar eliminaciones accidentales.

## 11.8. Experiencia móvil

Diseñar considerando:

- Pantallas pequeñas.
- Uso con una sola mano.
- Áreas táctiles adecuadas.
- Safe Areas.
- Teclado virtual.
- Scroll.
- Orientación vertical como prioridad.
- Accesibilidad.
- Contraste.
- Escalado de texto.

No utilizar patrones de diseño de escritorio como tablas horizontales difíciles de utilizar en teléfonos.

---

# 12. ESTADOS DE INTERFAZ

Cada pantalla debe contemplar:

- Loading.
- Success.
- Empty.
- Error.
- Offline.
- Data unavailable.

No mostrar pantallas vacías cuando todavía no existan registros.

En su lugar, mostrar un estado vacío con una explicación y una acción para crear el primer elemento.

Los errores deben ser comprensibles para el usuario y no mostrar excepciones técnicas.

---

# 13. SEGURIDAD E INTEGRIDAD

Aunque la aplicación funcione localmente, debe proteger la información.

Implementar:

- Almacenamiento privado.
- Validación de entradas.
- Restricciones de integridad.
- Transacciones.
- Manejo controlado de errores.
- Protección opcional mediante PIN.
- Protección de credenciales o secretos.
- Backups verificables.

No guardar contraseñas o secretos en texto plano.

No eliminar información histórica necesaria para calcular ganancias reales.

Priorizar el borrado lógico cuando existan relaciones históricas que deban conservarse.

---

# 14. PRUEBAS

Implementar pruebas desde las primeras etapas.

## Unit Tests

Probar:

- Conversión de monedas.
- Conversión de unidades.
- Costos históricos.
- Costos de reposición.
- Ganancias.
- Márgenes.
- Markup.
- Precios automáticos.
- Redondeos.
- Competitividad.
- Rentabilidad.
- Reglas de inventario.

## Repository Tests

Probar:

- Persistencia.
- Consultas.
- Actualizaciones.
- Eliminaciones.
- Transacciones.
- Relaciones.
- Migraciones.

## Widget Tests

Probar:

- Formularios.
- Validaciones.
- Estados vacíos.
- Estados de error.
- Componentes reutilizables.
- Interacciones principales.

## Integration Tests

Probar flujos completos:

1. Crear producto.
2. Registrar precio de compra.
3. Actualizar tasa.
4. Recalcular precio.
5. Crear combo.
6. Registrar pedido.
7. Registrar pago.
8. Actualizar inventario.
9. Consultar rentabilidad.
10. Crear respaldo.
11. Restaurar respaldo.

Los cálculos comerciales deben contar con casos límite y resultados esperados explícitos.

---

# 15. ESTRATEGIA DE IMPLEMENTACIÓN

No intentes generar todos los módulos simultáneamente.

Trabaja por fases, manteniendo siempre la arquitectura definida.

## Fase 1. Análisis y diseño

Antes de programar:

1. Inspecciona el proyecto.
2. Identifica si existe código previo.
3. Analiza los requisitos.
4. Define las entidades.
5. Diseña el modelo entidad-relación.
6. Define las relaciones y restricciones.
7. Diseña la navegación.
8. Define el sistema visual.
9. Documenta las decisiones arquitectónicas.

Entregables:

- Documento de arquitectura.
- Diagrama ER.
- Estructura de carpetas.
- Mapa de navegación.
- Design System.
- Plan de implementación.

## Fase 2. Fundación técnica

Implementar:

- Proyecto Flutter.
- Configuración de dependencias.
- Riverpod.
- GoRouter.
- Tema visual.
- Base de datos Drift.
- Migraciones.
- Manejo de errores.
- Componentes compartidos.

## Fase 3. Núcleo comercial

Implementar:

- Monedas.
- Tasas.
- Conversiones.
- Unidades.
- Motor de costos.
- Motor de precios.
- Redondeos.

Probar los cálculos antes de integrarlos en las pantallas.

## Fase 4. Catálogo y compras

Implementar:

- Categorías.
- Productos.
- Comercios.
- Proveedores.
- Precios de compra.
- Historial.
- Competencia.
- Compras.

## Fase 5. Combos e inventario

Implementar:

- Combos.
- Cálculo de costos.
- Precios.
- Rentabilidad.
- Competitividad.
- Movimientos de inventario.
- Disponibilidad.

## Fase 6. Gestión comercial

Implementar:

- Clientes.
- Pedidos.
- Pagos.
- Entregas.
- Cotizaciones.
- Compartir información.

## Fase 7. Finanzas y reportes

Implementar:

- Gastos.
- Caja.
- Conversiones.
- Ganancias reales.
- Rentabilidad.
- Reportes.
- Exportación.

## Fase 8. Respaldo y seguridad

Implementar:

- Copias locales.
- Exportación.
- Restauración.
- Validación de integridad.
- PIN.
- Permisos y roles si corresponde.

## Fase 9. Validación y entrega

Realizar:

- Pruebas completas.
- Corrección de errores.
- Optimización.
- Revisión visual.
- Verificación offline.
- Pruebas de actualización.
- Generación de APK release.

---

# 16. DOCUMENTACIÓN

Mantener documentación técnica actualizada.

Crear como mínimo:

```text
docs/
├── architecture.md
├── database.md
├── entity_relationship_diagram.md
├── navigation.md
├── design_system.md
├── business_rules.md
├── backup_strategy.md
├── testing_strategy.md
└── implementation_roadmap.md
```

Documentar las decisiones arquitectónicas importantes y sus motivos.

Actualizar la documentación cuando cambien las reglas o la estructura.

---

# 17. CRITERIOS DE CALIDAD

La aplicación se considerará correctamente desarrollada cuando:

- La arquitectura esté claramente separada.
- Los módulos sean independientes y reutilizables.
- No exista lógica comercial dentro de widgets.
- Los cálculos monetarios sean precisos.
- Los datos permanezcan en el dispositivo.
- La aplicación funcione sin Internet.
- Las operaciones críticas sean transaccionales.
- Los registros históricos se conserven.
- Los cambios de tasas no alteren operaciones cerradas.
- Las copias de seguridad sean restaurables.
- Las migraciones preserven los datos.
- La interfaz sea consistente y fácil de utilizar.
- Los componentes visuales sean reutilizables.
- Existan pruebas automatizadas para las reglas críticas.
- Se pueda generar una APK instalable y funcional.

---

# 18. INSTRUCCIÓN FINAL PARA EL AGENTE

**No comiences generando código de manera indiscriminada.**

Primero analiza el proyecto y transforma estos requisitos en un diseño técnico concreto.

Quiero que trabajes como un arquitecto de software que después implementa la solución, no como un generador de archivos aislados.

Sigue estas reglas de trabajo:

1. Analiza antes de implementar.
2. Diseña antes de construir.
3. Define las dependencias entre módulos.
4. Mantén las reglas comerciales centralizadas.
5. Implementa componentes reutilizables.
6. Prioriza la integridad de los datos.
7. Prueba cada funcionalidad antes de avanzar.
8. Documenta las decisiones relevantes.
9. No avances a una fase siguiente si la anterior tiene errores estructurales importantes.
10. No elimines ni sobrescribas código existente sin analizar su impacto.

Al terminar cada fase, presenta:

- Qué se implementó.
- Qué archivos se crearon o modificaron.
- Qué decisiones arquitectónicas se tomaron.
- Qué pruebas se ejecutaron.
- Qué errores o limitaciones existen.
- Qué queda pendiente.
- Cuál es el siguiente paso recomendado.

**Resultado esperado:** una APK Android Flutter de gestión comercial, completamente offline, con persistencia local confiable, arquitectura limpia, motor comercial preciso y una interfaz UI/UX moderna, minimalista y profesional.