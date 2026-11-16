# Análisis de la arquitectura y la implementación actual

## 1. Propósito y alcance

Este documento registra el estado verificado del proyecto `mercatto` al comenzar la fase P00 y satisface la tarea P00-T01, «Analizar la arquitectura y la implementación actual».

- Alcance: inspección de la estructura existente, capas, responsabilidades, dependencias, duplicaciones, acoplamientos, desviaciones y funcionalidades a preservar.
- Fuente funcional y arquitectónica de destino: `PROMPT_MAESTRO.MD`.
- Evidencia de implementación: archivos del repositorio y configuración ejecutable verificados en el entorno local.
- Fuera de alcance: formalización de la arquitectura objetivo, que corresponde a P00-T02; consolidated de decisiones y aprobación final, que corresponden a P00-T08.
- Restricción de cambios: esta tarea no propone ni ejecuta cambios estructurales, no agrega dependencias y no modifica código de aplicación existente.

El documento describe el estado actual y registra hallazgos. La arquitectura objetivo deberá formalizarse posteriormente, con base en estas brechas y sin asumir que el scaffold actual ya implementa Clean Architecture o Feature-First.

## 2. Fuentes de verdad

| Fuente | Uso en esta tarea |
|---|---|
| `PROMPT_MAESTRO.MD` | Especificación autoritativa del producto, stack, arquitectura, módulos, restricciones comerciales y criterios de calidad. |
| Project-control MCP | Plan oficial de fases y tareas, dependencias, criterios de aceptación y estado de implementación. |
| `AGENTS.md` | Convenciones del repositorio, inventario conocido, comandos verificados y advertencia de que la especificación no equivale a código implementado. |
| `pubspec.yaml`, `pubspec.lock` | Dependencias directas, versiones resueltas y restricciones del SDK. |
| `analysis_options.yaml` | Configuración efectiva del analizador estático. |
| `android/app/build.gradle.kts`, `android/local.properties` | Identidad Android, versionado de herramientas, firma release y rutas locales del SDK. |
| `lib/main.dart` | Único código Dart de aplicación y comportamiento visible actual. |
| `README.md` | Descripción mínima del scaffold; no documenta funcionalidades implementadas. |

Jerarquía de verificación aplicada: cada afirmación sobre la implementación se contrasta con los archivos del repositorio. Las referencias `§n` remiten a secciones de `PROMPT_MAESTRO.MD`.

## 3. Estado actual verificado de la implementación

### 3.1 Inventario previo a P00-T01

La estructura relevante del repositorio antes de esta tarea era:

```text
mercatto/
├── .atl/
├── .dart_tool/
├── .idea/
├── android/
├── lib/
│   └── main.dart
├── .gitignore
├── .metadata
├── AGENTS.md
├── analysis_options.yaml
├── PROMPT_MAESTRO.MD
├── pubspec.lock
├── pubspec.yaml
├── README.md
└── mercatto.iml
```

Constataciones:

- `lib/main.dart` es el único archivo Dart del proyecto.
- Android es la única plataforma generada; existen `android/settings.gradle.kts`, `android/build.gradle.kts`, `android/app/build.gradle.kts`, el wrapper de Gradle y los recursos yActivity Android estándar.
- No existen `ios/`, `web/`, `linux/`, `macos/` ni `windows/`.
- Antes de P00-T01 no existía `test/` ni `docs/`.
- No existe directorio `.git/`; el repositorio no está bajo control de versiones.
- No existen workflows de CI ni configuración de pre-commit.
- `.dart_tool/` y `.idea/` son artefactos o configuración local y están ignorados según `.gitignore`; `.atl/` existe y no fue modificado.

### 3.2 Punto de entrada y comportamiento actual

`lib/main.dart` define:

- `main()` → `runApp(const MainApp())`.
- `MainApp` como `StatelessWidget` público, con constructor const y `super.key`.
- `MaterialApp` sin `routes`, sin `onGenerateRoute`, sin `routerConfig`, sin `theme` ni `darkTheme`.
- `Scaffold` con un `Center` y el texto `Hello World!`.

No existe navegación, tema, gestión de estado, lógica comercial, persistencia, repositorios, casos de uso, validación ni manejo de errores.

### 3.3 Dependencias reales

Las únicas dependencias directas declaradas en `pubspec.yaml` son:

| Dependencia | Tipo | Versión o fuente |
|---|---|---|
| `flutter` | Dependencia principal | SDK de Flutter |
| `flutter_test` | Dependencia de desarrollo | SDK de Flutter |
| `flutter_lints` | Dependencia de desarrollo | `^6.0.0` |

`pubspec.lock` clasifica el resto de paquetes como `transitive`; pertenecen al toolchain de Flutter y de las dependencias de desarrollo.

No está instalado ningún elemento del stack objetivo de §3:

- Sin Riverpod.
- Sin Drift ni driver SQLite.
- Sin GoRouter.
- Sin Freezed ni json_serializable.
- Sin Decimal.
- Sin fl_chart.
- Sin intl.
- Sin path_provider.
- Sin image_picker.
- Sin file_picker.
- Sin share_plus.
- Sin flutter_secure_storage.

La ausencia de estas dependencias se verificó tanto en `pubspec.yaml` como en las entradas `direct main` y `direct dev` de `pubspec.lock`.

### 3.4 Toolchain y configuración de análisis

| Elemento | Estado verificado |
|---|---|
| Flutter | 3.44.8, registrado en `.dart_tool/version` y documentado en `AGENTS.md`. |
| Dart | 3.12.2, documentado en `AGENTS.md`. |
| Constraint del SDK Dart | `^3.12.2` en `pubspec.yaml`. |
| Lints | `analysis_options.yaml` extiende `package:flutter_lints/flutter.yaml`. |
| Reglas de capas | No existen reglas ni exclusiones por directorio. |

### 3.5 Configuración de Android

- Gradle usa Kotlin DSL: `android/build.gradle.kts` y `android/app/build.gradle.kts`.
- `namespace` y `applicationId` son `com.example.mercatto`.
- El TODO de `android/app/build.gradle.kts` deja sin resolver un `applicationId` único y definitivo.
- La variante `release` usa `signingConfig = signingConfigs.getByName("debug")`; el TODO asociado deja sin resolver la firma de producción.
- `compileOptions` fija Java 17 para source y target.
- `jvmTarget` de Kotlin es `JVM_17`.
- `android/local.properties` apunta `flutter.sdk` a `C:\development\flutter` y `sdk.dir` a `C:\Users\Alejandro\AppData\Local\Android\sdk`.
- La actividad nativa reside en `android/app/src/main/kotlin/com/example/mercatto/MainActivity.kt`, coherente con el namespace actual.

### 3.6 Hechos del entorno verificados

- `flutter analyze` pasa en el estado inicial y informa `No issues found`.
- `flutter test` falla en el estado inicial con `Test directory "test" not found` porque no existe `test/`.
- No hay repositorio Git: no existe `.git/`.
- P00-T01 crea el arnés mínimo en `test/app_smoke_test.dart`; la prueba fija el comportamiento visible actual de `MainApp`.

## 4. Análisis por capas

La clasificación de capas y responsabilidades proviene de §4.1 y §4.2. Shared y App son organizationalmente los niveles raíz definidos en §4.2.

| Capa | Estado | Contenido real | Responsabilidad esperada | Veredicto |
|---|---|---|---|---|
| Presentation | Parcial; aún no existe como capa organizable | `MainApp` en `lib/main.dart` | UI, interacción, providers, controladores y estados de presentación; sin SQL ni reglas comerciales (§4.1) | El único widget mezcla tres responsabilidades futuras: bootstrap de app/tema/router, página de una feature y shell de navegación. |
| Domain | No existe | Ningún archivo, entidad, contrato, caso de uso o servicio | Núcleo de negocio independiente de Flutter, Riverpod y Drift (§4.1) | Sin implementación; debe permanecer sin dependencia de Flutter y persistencia. |
| Data | No existe | Ningún datasource, DAO, DTO, mapper, converter ni repositorio | Acceso y almacenamiento local; los DAOs no se usan desde widgets ni entre módulos (§4.1) | Sin implementación; no existe persistencia local. |
| Core | No existe | Ninguna base de datos, respaldo, dinero, unidades, almacenamiento, errores, logging ni utilidad compartida | Infraestructura y servicios compartidos con responsabilidad definida (§4.1) | Sin implementación; no hay un dumping ground de infraestructura. |
| Shared | No existe | Ningún componente, formateador, validador, extensión o constante compartida | Elementos transversales de presentación y dominios de apoyo, sin lógica de negocio (§4.2, §11.4) | Sin implementación; solo deben extraerse patrones realmente repetidos. |
| App | No existe como nivel; parcialmente implícito | Bootstrap implícito en `main()` y `MaterialApp` dentro de `MainApp` | Bootstrap, router, tema y providers globales (`lib/app/`, §4.2) | `MainApp` hace de bootstrap, raíz visual y pantalla inicial; no hay separación ni navegación. |

Resultado transversal: `MainApp` mezcla responsabilidades que la arquitectura objetivo separará entre `lib/app/`, `lib/features/<feature>/presentation/` y el router/navigation shell. No se propone aquí cómo reorganizar el código; esa decisión corresponde a P00-T02, P00-T05 y P00-T06.

## 5. Dependencias entre presentación, dominio, persistencia e infraestructura

### 5.1 Estado actual

Actualmente no existen dependencias cruzadas entre Presentation, Domain, Data y Core porque:

- Solo hay código de Presentation.
- No existe Domain.
- No existe Data ni persistencia.
- No existe Core ni infraestructura de aplicación.
- `lib/main.dart` solo importa `package:flutter/material.dart`.

Por tanto, no hay una violación actual de las reglas de §4.3: todavía no existen módulos entre los que una dependencia prohibida pueda aparecer. La ausencia de problemas actuales no implica cumplimiento arquitectónico; solo refleja que la implementación aún no ha alcanzado el estado en el que esas reglas pueden ejercerse.

### 5.2 Reglas que deberán regir la arquitectura objetivo

Según §4.1 y §4.3:

- Presentation no accede directamente a DAOs, tablas ni SQL.
- Domain no depende de Flutter, Riverpod ni Drift.
- Data implementa los contratos de repositorio definidos en Domain.
- Un módulo se comunica con otro mediante contratos de dominio, casos de uso o servicios de aplicación.
- Ningún módulo importa DAOs ni modifica tablas de otro módulo.
- No se permiten dependencias circulares ni servicios globales que conozcan todos los módulos.

### 5.3 Aristas de dependencia reales hoy

| Arista | Evidencia | Naturaleza |
|---|---|---|
| `lib/main.dart` → Flutter SDK | `import 'package:flutter/material.dart';` | Dependencia de framework de presentación. |
| `pubspec.yaml` → `flutter_lints` | Dependencia de desarrollo `^6.0.0` | Configuración de análisis estático. |
| `flutter_lints` → `analysis_options.yaml` | `include: package:flutter_lints/flutter.yaml` | Reglas de lint activas. |
| Android Gradle plugin → Flutter Gradle plugin | `id("dev.flutter.flutter-gradle-plugin")` | Integración de build Android. |
| Flutter Gradle plugin → `flutter.sdk` | `android/local.properties` | Resolución del SDK Flutter en el entorno local. |

### 5.4 Hallazgo sobre enforcement

No existe hoy un mecanismo que prohíba:

- Que `lib/data/**` importe Flutter.
- Que `lib/domain/**` importe Flutter, Riverpod o Drift.
- Que `lib/features/**/presentation/**` acceda a un DAO o a SQL.
- Que un módulo importe directamente la capa Data de otro módulo.

Las reglas de §4.3 son actualmente convenciones, no restricciones verificadas automáticamente. Como hallazgo, P00-T06 y P00-T07 deben formalizar un mecanismo de enforcement y decidir si `analysis_options.yaml`, con exclusiones por directorio y reglas del analizador, puede cubrir las violaciones locales; cualquier dependencia arquitectónica que exceda el alcance del analizador requerirá una regla adicional.

## 6. Hallazgos

### 6.1 Duplicaciones

- No existen duplicaciones actuales: no hay cálculos, validadores, formateadores, consultas ni componentes de negocio repetidos.
- §2 exige no duplicar componentes, validaciones, cálculos ni formateadores.
- §6.3 exige centralizar las conversiones de unidades en un servicio especializado.
- §6.4 exige un motor de negocio independiente de UI y base de datos, con conversión de monedas, costos, precios, redondeos, competitividad y rentabilidad.
- El riesgo es futuro: al ausencia de una base común, cada módulo podría calcular precios o formatear importes por su cuenta.
- `core/business_engine/` con `exchange/`, `costing/`, `pricing/`, `competitiveness/` y `profitability/` (§6.4) no está asignado a ninguna tarea del plan actual.

### 6.2 Acoplamientos

- No existen acoplamientos entre módulos porque no hay módulos funcionales implementados.
- `MainApp` concentra configuración de app, construcción de UI y contenido de pantalla; es una concentración temporal del scaffold, no una regla arquitectónica.
- Dos valores del scaffold upstream se convertirán en riesgos de acoplamiento:
  - `com.example.mercatto` como namespace, `applicationId` y paquete Kotlin.
  - La variante `release` firmada con la clave debug.
- Estos valores no se modificaron en P00-T01; su resolución corresponde a diseño y entrega, no a esta tarea analítica.

### 6.3 Desviaciones arquitectónicas

- El stack objetivo de §3 está completamente sin instalar.
- La estructura feature-first y las cuatro capas de §4 no existen.
- No existe persistencia local, migraciones, motor comercial, router, tema, gestión de estado ni manejo de errores.
- No existe arnés de pruebas antes de P00-T01.
- No existía `docs/` antes de P00-T01.
- No existe control de versiones ni CI.
- La matriz priorizada de desviaciones se registra en la sección 7.

### 6.4 Funcionalidades existentes a preservar

No existen funcionalidades de negocio que preservar. El único comportamiento existente es la pantalla `Hello World!` creada por `MainApp`; P00-T01 la fija mediante `test/app_smoke_test.dart` como baseline verificable.

Esto importa porque varias tareas P01–P09 están redactadas como incrementos sobre una base que el repositorio no contiene:

- `P01-T02` presupone registros históricos existentes de tasas de cambio.
- `P02-T01` presupone un catálogo de productos existente al que «completar» foto y categoría.
- `P04-T02` presupone combos existentes y una ganancia general configurable como valor predeterminado.
- `P05-T01` presupone un margen mínimo configurable.
- `P09-T15` presupone una pantalla existente de Ajustes.

Esos elementos no están en el repositorio. Salvo que se cree la base faltante, esos criterios no pueden cumplirse literalmente con el incremento descrito.

## 7. Brecha contra PROMPT_MAESTRO.MD — desviaciones priorizadas

| ID | Desviación | Origen | Impacto | Prioridad | Tarea/fase sugerida |
|---|---|---|---|---|---|
| D-01 | Falta la fase de fundación técnica: Riverpod, GoRouter, tema, Drift, migraciones, manejo de errores y componentes compartidos no tienen tarea correspondiente; P00 es documental y P01 comienza con features. | §15, Fase 2 | El plan no es ejecutable de extremo a extremo desde el scaffold actual. | Crítica | Nueva fase de fundación entre P00 y P01. |
| D-02 | Decimal falta en el stack acordado de P00-T02, aunque §3 lo exige y §6.1 prohíbe `double` para dinero. | §3, §6.1, P00-T02 | El primer motor de precios podría nacer con precisión binaria y contaminar cálculos persistidos. | Crítica | Corregir el stack autorizado en P00-T02 y P00-T04 antes de P01. |
| D-03 | Falta un CRUD de Ajustes para la mayoría de los parámetros de §8.14; el plan solo cubre antigüedad máxima, PIN y roles. | §8.14 | P05-T01 y P04-T02 requieren valores configurables que ninguna tarea crea ni declara como dependencia. | Alta | Nueva tarea de Ajustes en P09 y dependencias desde P04/P05. |
| D-04 | Backups y restauración no tienen tarea de implementación; P00-T04 solo pide documentar la estrategia. | §10, §15 Fase 8, §17 | Copias restaurables, validación y recuperación quedan sin cobertura ejecutable. | Alta | Nueva fase o bloque de backup/restore antes de validación y entrega. |
| D-05 | No existe tarea de Dashboard. | §8.1 | Falta la visión general de actividad comercial indicada como módulo inicial. | Media | Nueva tarea de Dashboard después de la fundación. |
| D-06 | No existe creación de combos: solo hay costos, ganancia por producto, disponibilidad y lista de preparación. | §8.6 | No se puede crear un combo con productos, cantidades, precios manuales, duplicación o cotización. | Alta | Nueva tarea de creación y gestión de combos antes de pedidos. |
| D-07 | Falta el recálculo de precios al cambiar tasa o costo. | §8.7 | P05-T01 solo alerta por margen mínimo; no recalcula, compara antes/después ni conserva precios manuales. | Alta | Nueva tarea de recálculo y supresión de efectos sobre históricos. |
| D-08 | La rentabilidad por producto y combo está incompleta; P09-T06 cubre rentabilidad por cliente. | §8.12, §8.13 | Faltan ordenamientos, extremos, aporte por producto, productos básicos y reportes de rentabilidad. | Alta | Ampliar P09 con tareas de rentabilidad por producto y combo. |
| D-09 | No existe tarea para unidades ni conversiones dentro de familia. | §6.3 | La normalización de unidades queda sin servicio centralizado y sin base para comparaciones. | Alta | Nueva tarea en el núcleo comercial antes de catálogo y combos. |
| D-10 | No existe tarea para `AuditLog` ni para trazarabilidad histórica completa. | §7, §6.4 | Se dificulta auditar el historial financiero y la procedencia de snapshots. | Alta | Incorporar en P00-T03/P00-T04 y añadir persistencia de auditoría. |
| D-11 | Faltan tres tipos de movimiento de inventario: ajuste positivo, ajuste negativo y devolución. | §9 | El historial no cubre todos los cambios materiales definidos por el dominio. | Media | Ampliar P06 con las tres operaciones y sus pruebas. |
| D-12 | No existe tarea de entrega de APK release; la configuración Android release firma con clave debug. | §15 Fase 9, §17, `android/app/build.gradle.kts` | No se puede producir una release instalable con firma definitiva ni validar la entrega final. | Alta | Nueva tarea de validación y release al cierre. |
| D-13 | No existía arnés de pruebas; todas las tareas requieren `flutterAnalyze` y `flutterTest`, pero `flutter test` fallaba sin `test/`. | Project-control MCP, `AGENTS.md` | Ninguna tarea podía completarse según sus checks obligatorios. | Crítica | Resuelto en P00-T01 mediante `test/app_smoke_test.dart`; ampliar en P00-T07. |
| D-14 | No existe control de versiones ni CI, aunque `AGENTS.md` documenta un flujo de commits. | `AGENTS.md`, `.gitignore` | No hay trazabilidad, revisión ni ejecución automática de checks. | Alta | Inicializar control de versiones y añadir CI antes del desarrollo funcional. |
| D-15 | La identidad Android sigue en `com.example.mercatto`, con TODO upstream sin resolver. | `android/app/build.gradle.kts`, `android/app/src/main/kotlin/com/example/mercatto/MainActivity.kt` | La identidad pública y el paquete no son definitivos; cambiarlo después implica migración del paquete Kotlin. | Media | Decidir identidad en diseño y aplicarla en la fundación Android. |

Nota de conteo para D-03: §8.14 enumera 10 parámetros configurables, no 9. El plan cubre 3 y deja 7 sin tarea: recargo CUP, ganancia predeterminada, ganancia mínima por producto, ganancia predeterminada por combo, redondeos generales, redondeos por combo y ahorro mínimo frente a competencia.

## 8. Entradas para las tareas P00-T02 a P00-T08

| Tarea | Entrada concreta desde este análisis | Pregunta abierta que debe resolver |
|---|---|---|
| P00-T02 | Estado real de capas, dependencia actual del scaffold y discrepancia entre §3 y el stack escrito en P00-T02. | ¿Cuál es el stack autorizado, incluyendo Decimal y el resto de paquetes de §3, y cuál es la estructura feature-first formal? |
| P00-T03 | Ausencia total de Domain y requisitos de entidades, snapshots e inmutabilidad de §7. | ¿Qué entidades, agregados, value objects, invariantes y contratos de repositorio forman el núcleo? |
| P00-T04 | No existe persistencia; §6.1 exige precisión decimal y §10 exige snapshot consistente con WAL. | ¿Qué representación decimal y qué estrategia de migraciones, backup, validación y restauración se adopta? |
| P00-T05 | `MainApp` no tiene router, tema ni estado; solo existe una pantalla estática. | ¿Cómo fluirán presentation → use cases → repositories, qué rutas existarán y cómo se representarán los estados de UI? |
| P00-T06 | No existen features, Core ni Shared; §11.4 exige extraer solo patrones reales. | ¿Qué límites y reglas de dependencias se aplican a cada feature, qué reside en Core y qué se extrae a Shared? |
| P00-T07 | El baseline de pruebas ya existe con `flutter test`; cada tarea del plan exige `flutterAnalyze` y `flutterTest`. | ¿Qué reglas requieren pruebas unitarias, integración, repositorio, persistencia, migraciones y verificación offline? |
| P00-T08 | La matriz D-01–D-15 registra las desviaciones y el plan está bloqueado por la fase P00. | ¿Qué decisiones se aprueban y cómo se corrige el plan antes de habilitar las fases funcionales? |

**Criterio de cierre de P00-T08:** la aprobación debe ser explícita y el diseño debe quedar consolidado antes de iniciar cualquier implementación funcional.

## 9. Trampas de diseño a preservar en la fase de diseño

Estas restricciones proceden de la especificación y deben conservarse durante la formalización de la arquitectura.

| Regla | Referencia |
|---|---|
| Nunca usar `double` para dinero, tasas de cambio ni cálculos financieros; usar Decimal o punto fijo controlado y redondear solo donde la regla comercial lo requiera. | §6.1 |
| Si los valores Decimal se almacenan como TEXT en SQLite, nunca agregar ni ordenar en SQL como si fueran números; calcular en Dart o usar una representación numérica escalada. | §6.1 |
| Margen y markup no son sinónimos; sus definiciones deben documentarse y probarse por separado. | §6.4, §14 |
| Los snapshots de costo histórico, costo de adquisición, tasa usada en una compra, precio aplicado a pedidos confirmados y composición de pedidos confirmados son inmutables; un cambio posterior de tasa no debe mutarlos. | §2, §6.4, §7, §8.7 |
| No copiar el archivo SQLite mientras haya operaciones WAL pendientes; el backup debe ser un snapshot consistente. | §10 |
| Restaurar exige validar primero, restaurar en un entorno temporal y luego intercambiar; si falla, se conserva el estado anterior. | §10 |
| No precrear los 19 componentes enumerados en `shared/components/`; §11.4 exige extraer solo patrones reales de repetición. | §11.4 |
| Cada pantalla debe manejar loading, success, empty, error, offline y data unavailable; el estado vacío debe explicar la ausencia y ofrecer una acción de creación. | §12 |
| Ninguna funcionalidad puede depender de Internet; no se permiten backend, Firebase, Supabase ni APIs remotas. | §2, §5 |
| Al cerrar cada fase se debe presentar qué se implementó, archivos creados o modificados, decisiones arquitectónicas, pruebas ejecutadas, errores o limitaciones pendientes y siguiente paso recomendado. | §18 |

Consecuencia de diseño: el motor comercial debe poder probarse sin iniciar Flutter ni abrir la base de datos (§6.4), y las operaciones que afecten varias tablas deben ser transaccionales (§5.1).

## 10. Registro de hallazgos

Este registro satisface el criterio de aceptación 4 de P00-T01: los hallazgos se documentan antes de proponer cambios estructurales.

Desviaciones registradas:

- D-01: falta la fase de fundación técnica.
- D-02: Decimal falta en el stack acordado.
- D-03: falta un CRUD de Ajustes para siete parámetros.
- D-04: faltan tareas de implementación de backup y restauración.
- D-05: falta Dashboard.
- D-06: falta creación y gestión de combos.
- D-07: falta el recálculo de precios.
- D-08: falta completitud de rentabilidad por producto y combo.
- D-09: faltan unidades y conversiones centralizadas.
- D-10: falta AuditLog y trazabilidad histórica completa.
- D-11: faltan tres tipos de movimiento de inventario.
- D-12: falta entrega de APK release con firma definitiva.
- D-13: faltaba el arnés de pruebas obligatorio.
- D-14: faltan control de versiones y CI.
- D-15: la identidad Android sigue siendo provisional.

No se realizó ningún cambio estructural en P00-T01. Los únicos archivos creados son `docs/architecture.md` y `test/app_smoke_test.dart`; no se modificaron `pubspec.yaml`, `pubspec.lock`, `lib/main.dart`, `analysis_options.yaml`, archivos Android ni las fuentes de verdad del proyecto.
