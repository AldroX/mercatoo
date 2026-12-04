# Registro de Decisiones Arquitectónicas (ADR) y Aprobación Técnica

## 1. Propósito y alcance

Este documento formaliza la tarea **P00-T08**: «Documentar y aprobar las decisiones arquitectónicas». Consolida:

- Todas las decisiones arquitectónicas de P00-T02 a P00-T07 con justificaciones y alternativas descartadas.
- Comparación entre implementación actual (scaffold) y arquitectura objetivo.
- Priorización de desviaciones para plan de implementación.
- Criterios de entrada explícitos para tareas funcionales (P01+).
- Aprobación formal del diseño técnico como **gate de entrada a fases funcionales**.

Fuente de verdad: `PROMPT_MAESTRO.MD`, `docs/target_architecture.md` (P00-T02), `docs/domain_model.md` (P00-T03), `docs/data_persistence.md` (P00-T04), `docs/state_and_navigation.md` (P00-T05), `docs/component_architecture.md` (P00-T06), `docs/testing_strategy.md` (P00-T07).

---

## 2. Resumen de decisiones arquitectónicas (ADR)

### ADR-001: Clean Architecture + Feature-First + Repository Pattern + DI + Offline-First

| Decisión | Justificación | Alternativas descartadas |
|---|---|---|
| **Clean Architecture** (Presentation, Domain, Data, Core) | Separación estricta: Domain testeable sin Flutter/DB; Data encapsula Drift; Presentation no toca persistencia | Layered architecture clásico (sin Domain puro), MVVM sin separación Data/Domain |
| **Feature-First** (módulos por capacidad de negocio) | Cada feature encapsula su dominio; impacto acotado; equipos paralelos | Layer-First (todo domain junto, todo data junto) — crea acoplamiento transversal |
| **Repository Pattern** (contratos en Domain, impl en Data) | Inversión de dependencia; test doubles fáciles; swap de persistencia | Active Record, DAOs expuestos directamente a Presentation |
| **Dependency Injection** (Riverpod en App/Presentation) | Composición explícita, overrides de prueba, scoped providers | `get_it` + `injectable` (más boilerplate), manual DI |
| **Offline-First** (DB local = fuente de verdad, sin backend obligatorio) | Requisito de negocio: operación en campo sin Internet; auditoría local | Firebase/Supabase sincronizado, backend propio con sync — descartado por requerimiento offline estricto |

**Estado:** ✅ **APROBADO** — Formalizado en `docs/target_architecture.md` §2, §4, §9.

---

### ADR-002: Stack Tecnológico Autorizado

| Tecnología | Rol | Versión (resolver en pubspec) | Justificación |
|---|---|---|---|
| Flutter / Dart | Framework / Lenguaje | SDK ^3.12.2 | Requisito base |
| Riverpod | Estado + DI | ^2.5.0 | Type-safe, compile-time safe, scoped |
| Drift | SQLite ORM | ^2.18.0 | Type-safe queries, migraciones, DAOs |
| SQLite (sqlite3) | Motor DB embebido | ^3.5.0 | Nativo Android, cero config |
| GoRouter | Navegación | ^14.0.0 | Declarativo, deep links, nested nav |
| Freezed | Inmutables, union types | ^2.5.0 | Entities, VOs, states sin boilerplate |
| json_serializable | Serialización DTOs | ^6.8.0 | Intercambio local, backup JSON |
| **Decimal** | Precisión monetaria | ^3.0.0 | **Crítico**: no `double` para dinero |
| fl_chart | Gráficos | ^0.69.0 | Exchange rates, profitability |
| intl | i18n, formatos | ^0.19.0 | Fechas, números, monedas |
| path_provider | Directorios privados | ^2.1.0 | DB, backup, imágenes |
| image_picker | Fotos productos | ^1.1.0 | Cámara/galería |
| file_picker | Backup import/export | ^8.0.0 | Selección archivos |
| share_plus | Compartir exports | ^10.0.0 | Share sheet nativo |
| flutter_secure_storage | Secrets (PIN, claves) | ^9.0.0 | No datos comerciales |
| flutter_test / integration_test | Testing | SDK | Framework nativo |
| mocktail | Mocks/Fakes | ^1.0.0 | Use case tests |
| drift_dev | Generación código | ^2.18.0 | Build-time |
| golden_toolkit | Golden tests | ^0.15.0 | UI regression (opcional) |
| coverage / lcov | Coverage reports | ^1.6.0 / ^0.2.0 | CI thresholds |

**Alternativas descartadas:**
- `floor` (ORM) → Drift superior en migraciones, type-safety, DAOs
- `hive` / `objectbox` → No relacional, sin SQL, migraciones limitadas
- `provider` / `bloc` / `cubit` → Riverpod gana en DI integrado, scoped, testing
- `auto_route` → GoRouter más maduro, deep links, navegación web-compatible
- `dart:ffi` + custom Decimal → Paquete `decimal` probado, mantenido
- `sqflite` raw → Drift genera código, evita SQL strings

**Estado:** ✅ **APROBADO** — Formalizado en `docs/target_architecture.md` §3. Pendiente: `flutter pub add` exacto en P01 bootstrap.

---

### ADR-003: Modelo de Dominio — Entidades, Agregados, Value Objects

| Decisión | Justificación | Referencia |
|---|---|---|
| 19 agregados raíz (AppSettings, Currency, Product, Purchase, Combo, Stock, Order, Payment, Delivery, Expense, CashRegister, AuditLog...) | Cobertura completa `PROMPT_MAESTRO.MD` §7 | `domain_model.md` §3 |
| `Money` (Decimal + Currency) como VO único para importes | Precisión, inmutabilidad, aritmética segura | `domain_model.md` §4.1 |
| `Purchase` ≠ `PurchasePrice` (compra real vs observación) | Requisito explícito §7: no mezclar | `domain_model.md` §3.4 |
| Snapshots históricos inmutables: `PurchaseItem.costSnapshot`, `OrderItem.unitPrice+costSnapshot`, `ExchangeRate.snapshot` en Purchase | Integridad histórica, auditoría, profit real vs proyectado | `domain_model.md` §6.2, 6.5, 6.9 |
| Replacement cost recalculable; historical cost inmutable | Distinción profit real (costo histórico) vs proyectado (replacement) | `domain_model.md` §6.11, §9 |
| Margin = profit/price; Markup = profit/cost (distintos) | Evitar confusión comercial | `domain_model.md` §4.7, §6.12 |
| 6 tipos exactos de `StockMovement` | Trazabilidad completa, sin tipos abiertos | `domain_model.md` §6.8 |

**Estado:** ✅ **APROBADO** — Formalizado en `docs/domain_model.md` §3–6.

---

### ADR-004: Persistencia Local — Drift + SQLite + Migraciones No Destructivas

| Decisión | Justificación | Referencia |
|---|---|---|
| Una única instancia `AppDatabase` (singleton) en `core/database/` | Fuente de verdad única, control de ciclo de vida | `data_persistence.md` §2 |
| 31 tablas desde 12 agregados, PK UUID, FK, constraints, índices | Integridad referencial, performance queries | `data_persistence.md` §3 |
| `Decimal` almacenado como `TEXT` (no REAL) + converters | Sin pérdida precisión, no agregar/ordenar en SQL como numérico | `data_persistence.md` §4 |
| Migraciones versionadas `schemaVersion` (1, 2, 3...), no destructivas | Preservar datos existentes, rollback posible | `data_persistence.md` §5 |
| Backup: `backup.zip` con `manifest.json` + `database.sqlite` + `images/` | Restauración atómica, validación checksum, WAL-safe copy | `data_persistence.md` §6 |
| Type converters centralizados: `MoneyConverter`, `DecimalConverter`, `UuidConverter`, `DateTimeConverter` | Single source of truth para serialización | `data_persistence.md` §4 |

**Estado:** ✅ **APROBADO** — Formalizado en `docs/data_persistence.md`.

---

### ADR-005: Gestión de Estado y Navegación — Riverpod + GoRouter

| Decisión | Justificación | Referencia |
|---|---|---|
| Riverpod: providers por feature en `presentation/providers/`, globales en `app/providers/` | Separación responsabilidades, testing con overrides | `state_and_navigation.md` §2 |
| Flujo: Presentation → Use Case → Repository Contract → Data (Drift) → SQLite | Unidireccional, Domain no conoce framework | `state_and_navigation.md` §3 |
| GoRouter: rutas jerárquicas, typed navigation, redirect para auth/guards | Centralizado, deep links, type-safe params | `state_and_navigation.md` §4 |
| Estados UI: `AsyncValue` (loading, data, error) + `Refreshable` para pull-to-refresh | Consistencia UX, invalidation explícita | `state_and_navigation.md` §5 |
| No providers en Domain ni Data | Domain puro, Data solo implementa contratos | `target_architecture.md` §4.1 |

**Estado:** ✅ **APROBADO** — Formalizado en `docs/state_and_navigation.md`.

---

### ADR-006: Arquitectura de Componentes — Core / Shared / App / Features

| Decisión | Justificación | Referencia |
|---|---|---|
| `core/`: capacidades técnicas puras (Dart) — database, business_engine, money, units, backup, storage, errors, logging | Reutilización sin acoplar a features; testeable sin Flutter | `component_architecture.md` §5.1 |
| `shared/`: solo UI/presentación — components, formatters, validators, extensions, constants | Evitar lógica de negocio en shared; extracción por repetición real | `component_architecture.md` §5.2, §9 |
| `app/`: composición global — bootstrap, router, theme, providers globales | No reemplaza capas internas de features | `component_architecture.md` §5.3 |
| Features: API pública = solo `domain/` (contratos, entities, use cases) | Encapsulamiento, impacto acotado | `component_architecture.md` §4, §6.3 |
| Comunicación entre features: solo contratos Domain (repositorios, use cases) | Sin ciclos, sin DAOs compartidos, sin servicios globales | `component_architecture.md` §7, §8 |
| Anti-circularidad: regla dirección única, lint en CI | Enforcement automático | `component_architecture.md` §7.2 |

**Estado:** ✅ **APROBADO** — Formalizado en `docs/component_architecture.md`.

---

### ADR-007: Estrategia de Pruebas y Quality Gates

| Decisión | Justificación | Referencia |
|---|---|---|
| Pirámide: Domain unit (≥90%) → Data integration (≥80%) → Widget/Provider (≥60%) → E2E | Base sólida, feedback rápido, confianza en persistencia | `testing_strategy.md` §2 |
| Domain: tests puros Dart VM, Fakes para repositorios (no mocks) | Velocidad, sin Flutter, estado real en Fakes | `testing_strategy.md` §3.5 |
| Data: DB real en memoria (`NativeDatabase.memory()`) para DAOs, Repos, Migraciones, Converters | Fidelidad real, transacciones, constraints | `testing_strategy.md` §4 |
| Offline-first verification obligatoria (6 tests) | Requisito arquitectónico no negociable | `testing_strategy.md` §6 |
| CI: `flutter analyze --fatal-infos`, `flutter test --coverage`, thresholds, `dart format` | Quality gate automático, sin warnings en main | `testing_strategy.md` §7 |

**Estado:** ✅ **APROBADO** — Formalizado en `docs/testing_strategy.md`.

---

## 3. Comparación: Implementación Actual vs Arquitectura Objetivo

| Aspecto | Actual (scaffold) | Objetivo (P00 docs) | Desviación | Prioridad |
|---|---|---|---|---|
| **Estructura `lib/`** | `main.dart` solo | `app/`, `core/`, `features/`, `shared/` | **Total** — crear todo | **P0** (bootstrap P01) |
| **Dependencias** | Solo Flutter SDK + lints | 20+ paquetes (Riverpod, Drift, Decimal, GoRouter, Freezed, ...) | **Total** — `flutter pub add` | **P0** (bootstrap P01) |
| **Domain Layer** | No existe | 19 features × (entities, VOs, repos, use cases) | **Total** — implementar | **P1** (por feature) |
| **Data Layer** | No existe | Drift DB, 31 tablas, DAOs, converters, migraciones, repos impl | **Total** — implementar | **P1** (core database + por feature) |
| **Presentation** | `MaterialApp` + Hello World | Feature pages, widgets, providers, GoRouter | **Total** — implementar | **P1** (por feature) |
| **Core** | No existe | `business_engine`, `money`, `units`, `backup`, `storage`, `errors`, `logging` | **Total** — implementar | **P0-P1** (core base + por feature) |
| **Shared** | No existe | Components, formatters, validators, extensions | **Parcial** — a medida que se repita | **P2** (extracción bajo demanda) |
| **Tests** | 1 smoke test | Pirámide completa + offline verification | **Total** — implementar | **P1** (por feature + core) |
| **CI/CD** | No existe | GitHub Actions: analyze, test, coverage, format | **Total** — crear | **P0** (bootstrap P01) |
| **Navegación** | No existe | GoRouter con 19 features | **Total** — implementar | **P1** (app router + por feature) |
| **Tema/UI** | Material 3 default | `app/theme/` personalizado | **Parcial** — base + refinamiento | **P2** |
| **Backup/Restore** | No existe | `core/backup/` + `settings` feature | **Total** — implementar | **P1** (settings feature) |

### Plan de implementación priorizado (bootstrap + P01)

| Orden | Trabajo | Fase | Dependencia |
|---|---|---|---|
| 1 | `flutter pub add` stack completo + `flutter pub get` | **P01-bootstrap** | — |
| 2 | `core/errors` (`Either`, `Failure`), `core/constants`, `core/utils` | **P01-bootstrap** | 1 |
| 3 | `core/money/` (`Money`, `Currency`, `Decimal` ops) | **P01-bootstrap** | 2 |
| 4 | `core/units/` (`Unit`, `UnitConverter`) | **P01-bootstrap** | 2 |
| 5 | `core/database/` — `AppDatabase`, tablas base (settings, catalog, exchange), DAOs, converters, migración V1 | **P01-bootstrap** | 1, 3, 4 |
| 6 | `core/business_engine/` — `CurrencyConverter`, `ExchangeRateResolver` | **P01-bootstrap** | 3, 4 |
| 7 | `app/` — `bootstrap.dart`, `app.dart`, `router/`, `theme/`, `providers/` | **P01-bootstrap** | 5 |
| 8 | **Feature `exchange_rates`** completa (domain, data, presentation) | **P01-T01/T02** | 5, 6, 7 |
| 9 | **Feature `products`** (incluye categories, units) | **P02** | 5, 7 |
| 10 | **Feature `purchases`** + integración `inventory` (stock entries) | **P03** | 5, 7, 8, 9 |
| ... | Resto features según dependencias MCP | P04–P09 | — |

---

## 4. Criterios de Entrada para Tareas Funcionales (P01+)

**Antes de iniciar CUALQUIER task funcional (P01-T01 en adelante), debe cumplirse:**

### 4.1 Bootstrap completado (P01-pre)
- [ ] `pubspec.yaml` con todas las dependencias del ADR-002 resueltas (`flutter pub get` OK)
- [ ] `flutter analyze` sin issues
- [ ] `flutter test` pasa (smoke test + nuevos tests core)
- [ ] Estructura `lib/` creada: `app/`, `core/`, `features/`, `shared/`
- [ ] `core/errors/` (`Either`, `Failure`, `ErrorCodes`) implementado y testeado
- [ ] `core/money/` (`Money`, `Currency`, operaciones, converters) implementado y testeado (≥90% coverage)
- [ ] `core/units/` (`Unit`, `UnitConverter`, familias) implementado y testeado
- [ ] `core/database/` — `AppDatabase` singleton, tablas V1, DAOs base, converters, migración V1, tests integración
- [ ] `core/business_engine/exchange/` — `CurrencyConverter`, `ExchangeRateResolver` testeados
- [ ] `app/` — `bootstrap.dart` (inicializa DB, logging, error handling), `app.dart` (MaterialApp.router), `router/` (GoRouter base), `theme/` (Material 3 base), `providers/` (global providers: database, settings)
- [ ] CI pipeline creado (`.github/workflows/quality.yml`) con analyze, test, coverage thresholds, format
- [ ] `git commit` con mensaje convencional: `chore: bootstrap architecture (P01-pre)`

### 4.2 Por cada Feature Task (P01-T01, P02-T01, etc.)
- [ ] **Específica del feature**: Domain contracts (repos, use cases, entities, VOs) definidos en `features/<feature>/domain/`
- [ ] **Específica del feature**: Data layer implementado (DAOs si nuevos, datasources, DTOs, mappers, repo impl) con tests integración (≥80% coverage data)
- [ ] **Específica del feature**: Presentation layer (pages, widgets, providers) con widget/provider tests (≥60% coverage presentation)
- [ ] **Específica del feature**: Rutas GoRouter registradas en `app/router/`
- [ ] **Integración**: Use cases usan contratos Domain de otras features (no DAOs directos)
- [ ] **Tests offline**: Persistence survival, backup/restore (si aplica), transaccionalidad (si aplica)
- [ ] **Quality gate**: `flutter analyze --fatal-infos` + `flutter test --coverage` pasan local y en CI
- [ ] **Code review**: PR aprobado (1 reviewer mínimo)
- [ ] **Merge**: Squash merge a `main` con mensaje convencional: `feat(<feature>): <descripción> (PXX-TYY)`

### 4.3 Gate global P00 → P01
- [ ] **Este documento (P00-T08) aprobado y firmado** por stakeholder técnico
- [ ] Todos los docs P00 versionados en `main`: `target_architecture.md`, `domain_model.md`, `data_persistence.md`, `state_and_navigation.md`, `component_architecture.md`, `testing_strategy.md`, `architecture_decision_record.md` (este)
- [ ] Bootstrap (4.1) completado y mergeado a `main`

---

## 5. Registro de Alternativas Descartadas (Resumen)

| Decisión | Alternativa | Por qué se descartó |
|---|---|---|
| Arquitectura | MVVM sin Domain puro | Domain no testeable sin Flutter; acoplamiento Presentation-Data |
| Arquitectura | Layer-First (no Feature-First) | Cambios transversales, equipos bloqueados, acoplamiento alto |
| Estado | `provider` / `bloc` / `cubit` | Riverpod: DI integrado, scoped, compile-time safe, testing nativo |
| Navegación | `auto_route` / `fluro` / `Navigator 1.0` | GoRouter: declarativo, deep links, nested, web-compatible, mantenido |
| Persistencia | `sqflite` raw / `floor` / `hive` / `objectbox` | Drift: type-safe, migraciones, DAOs, generated code, SQL power |
| Dinero | `double` / `int` (centavos) / custom fixed-point | `Decimal`: probado, mantenido, aritmética exacta, estándar |
| DI | `get_it` + `injectable` / manual | Riverpod ya hace DI; menos boilerplate, overrides de prueba |
| Testing mocks | `mockito` (codegen) | `mocktail`: sin codegen, Dart puro, null-safe, simple |
| CI | GitLab CI / Bitrise / Codemagic | GitHub Actions: nativo, gratis para open source, matrix, cache |

---

## 6. Restricciones y Riesgos Conocidos

| Restricción / Riesgo | Mitigación |
|---|---|
| **Drift + Flutter 3.24+**: breaking changes frecuentes | Fijar versiones en `pubspec.lock`; testear upgrade en rama aparte |
| **Decimal performance**: operaciones lentas en listas grandes | Usar `Decimal` solo en Domain; en Data converters a `String`; cachear cálculos frecuentes |
| **Migraciones Drift**: complejas si cambian FK/constraints | Migraciones incrementales, testear cada Vn→Vn+1 en CI, `onUpgrade` con transacción |
| **Riverpod 2.x**: breaking changes vs 1.x | Usar `^2.5.0`; leer changelog antes de upgrade; tests de providers como regression |
| **GoRouter 14+**: API changes | Fijar versión; integration tests de navegación crítica |
| **Tamaño APK**: 20+ deps + Drift + SQLite nativo | `flutter build apk --split-per-abi`; `proguard` en release; revisar deps no usadas |
| **Offline-first real**: testing en dispositivo sin red | Device farm o physical device en CI para integration tests offline |
| **Backup/restore**: corrupción si app mata durante write | WAL mode SQLite; write a temp + atomic rename; checksum manifest; validar al importar |

---

## 7. Aprobación Formal

### 7.1 Firmas requeridas

| Rol | Nombre | Firma | Fecha |
|---|---|---|---|
| **Tech Lead / Arquitecto** | | | |
| **Product Owner** | | | |
| **QA Lead** | | |

### 7.2 Criterios de aprobación

Esta arquitectura se considera **APROBADA** cuando:

1. ✅ Todos los ADR (001–007) documentados y sin objeciones abiertas.
2. ✅ Comparación actual vs objetivo completada con plan priorizado.
3. ✅ Criterios de entrada (Sección 4) definidos y aceptados.
4. ✅ Restricciones y riesgos (Sección 6) reconocidos.
5. ✅ Firmas de Tech Lead + Product Owner + QA Lead obtenidas.

**Una vez firmado, este documento habilita el inicio de P01 (bootstrap + tasas de cambio).**

---

## 8. Trazabilidad de aceptación (P00-T08)

| Criterio de aceptación | Secciones de este documento |
|---|---|
| Consolidar la arquitectura, estructura de módulos, reglas de dependencia y decisiones técnicas en documentación del proyecto. | Sección 2 (ADR 001–007), Sección 3 (comparación) |
| Registrar las decisiones relevantes, sus justificaciones, alternativas descartadas y restricciones. | Sección 2 (tabla por ADR), Sección 5 (alternativas), Sección 6 (restricciones) |
| Comparar la implementación actual con la arquitectura objetivo y priorizar las desviaciones. | Sección 3 (tabla desviaciones + plan priorizado) |
| Dejar explícitos los criterios que deben cumplir las tareas funcionales antes de comenzar su implementación. | Sección 4 (bootstrap + por feature + gate global) |
| Obtener la aprobación del diseño técnico como condición de entrada para las fases funcionales. | Sección 7 (firmas + criterios) |

---

## 9. Próximos pasos inmediatos (Post-Aprobación)

1. **Crear rama `chore/p01-bootstrap`** desde `main`
2. Ejecutar `flutter pub add` para todo el stack (ADR-002)
3. Implementar `core/errors`, `core/money`, `core/units`, `core/constants`, `core/utils`
4. Implementar `core/database` (AppDatabase, tablas V1, DAOs, converters, migración V1)
5. Implementar `core/business_engine/exchange`
6. Implementar `app/` (bootstrap, router, theme, providers)
7. Tests unit/integration para core (≥90% domain, ≥80% data)
8. Crear `.github/workflows/quality.yml`
9. `flutter analyze --fatal-infos` + `flutter test --coverage` → verde
10. PR → review → merge a `main`
11. **Crear rama `feature/P01-T01-exchange-rates`** → implementar feature completa
12. Continuar según dependencias MCP (`get_next_task`)

---

**End of document.**