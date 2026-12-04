# Arquitectura de Componentes y Módulos Reutilizables

## 1. Propósito y alcance

Este documento formaliza la tarea **P00-T06**: «Definir la arquitectura de componentes y módulos reutilizables». Establece:

- Los límites de cada feature y criterios para compartir componentes.
- Qué elementos pertenecen a `lib/core/` y cuáles permanecen dentro de una feature.
- Reglas para evitar dependencias circulares y componentes compartidos que concentren lógica de negocio.
- Convenciones de nombres, estructura de carpetas y responsabilidades.

Fuente de verdad: `PROMPT_MAESTRO.MD`, `docs/target_architecture.md` (P00-T02), `docs/domain_model.md` (P00-T03). Este documento **no modifica** decisiones de esas tareas; las concreta en límites ejecutables y convenciones de implementación.

---

## 2. Resumen de decisiones

| Decisión | Aplicación |
|---|---|
| **Feature = unidad de modularidad** | Cada feature expone contratos de dominio; su implementación interna es privada. |
| **Core = capacidades técnicas puras** | `core/business_engine/`, `core/money/`, `core/units/`, `core/database/`, `core/backup/`, `core/storage/`, `core/errors/`, `core/logging/`, `core/constants/`, `core/utils/`. No importan `features/`. |
| **Shared = UI y apoyo de presentación** | Componentes visuales, formatters, validadores de entrada, extensions, constantes de UI. No contienen reglas de negocio ni DAOs. |
| **App = composición global** | `lib/app/` compila providers, router, tema y bootstrap; no reemplaza capas internas de features. |
| **Anti-circularidad** | Regla de dirección única; contratos de dominio son la única API pública entre features. |
| **Extracción a Shared solo por repetición real** | No se precrean componentes; se extrae cuando hay ≥2 usos reales y responsabilidad estable. |

---

## 3. Árbol de directorios definitivo

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   ├── bootstrap.dart
│   ├── router/
│   │   ├── app_router.dart
│   │   ├── routes.dart
│   │   └── route_paths.dart
│   ├── theme/
│   │   ├── app_theme.dart
│   │   ├── color_scheme.dart
│   │   └── typography.dart
│   └── providers/
│       ├── app_providers.dart
│       └── global_providers.dart
├── core/
│   ├── database/
│   │   ├── app_database.dart
│   │   ├── database_provider.dart
│   │   ├── tables/
│   │   │   ├── settings_table.dart
│   │   │   ├── catalog_tables.dart
│   │   │   ├── exchange_tables.dart
│   │   │   ├── purchase_tables.dart
│   │   │   ├── inventory_tables.dart
│   │   │   ├── order_tables.dart
│   │   │   ├── finance_tables.dart
│   │   │   └── audit_table.dart
│   │   ├── daos/
│   │   │   ├── settings_dao.dart
│   │   │   ├── catalog_dao.dart
│   │   │   ├── exchange_dao.dart
│   │   │   ├── purchase_dao.dart
│   │   │   ├── inventory_dao.dart
│   │   │   ├── order_dao.dart
│   │   │   ├── finance_dao.dart
│   │   │   └── audit_dao.dart
│   │   ├── converters/
│   │   │   ├── money_converter.dart
│   │   │   ├── decimal_converter.dart
│   │   │   ├── uuid_converter.dart
│   │   │   └── datetime_converter.dart
│   │   └── migrations/
│   │       ├── migration_v1.dart
│   │       └── schema_version.dart
│   ├── business_engine/
│   │   ├── exchange/
│   │   │   ├── currency_converter.dart
│   │   │   └── exchange_rate_resolver.dart
│   │   ├── costing/
│   │   │   ├── purchase_cost_calculator.dart
│   │   │   └── replacement_cost_calculator.dart
│   │   ├── pricing/
│   │   │   ├── product_pricing_engine.dart
│   │   │   ├── combo_pricing_engine.dart
│   │   │   ├── profit_calculator.dart
│   │   │   └── rounding_engine.dart
│   │   ├── competitiveness/
│   │   │   └── competitor_comparator.dart
│   │   └── profitability/
│   │       ├── product_profitability.dart
│   │       └── combo_profitability.dart
│   ├── money/
│   │   ├── money.dart
│   │   ├── money_operations.dart
│   │   └── money_extensions.dart
│   ├── units/
│   │   ├── unit.dart
│   │   ├── unit_converter.dart
│   │   └── unit_families.dart
│   ├── backup/
│   │   ├── backup_service.dart
│   │   ├── backup_manifest.dart
│   │   ├── export_import.dart
│   │   └── validation.dart
│   ├── storage/
│   │   ├── storage_service.dart
│   │   └── paths.dart
│   ├── errors/
│   │   ├── failure.dart
│   │   ├── either.dart
│   │   ├── error_codes.dart
│   │   └── error_translator.dart
│   ├── logging/
│   │   ├── logger.dart
│   │   └── log_levels.dart
│   ├── constants/
│   │   ├── app_constants.dart
│   │   ├── database_constants.dart
│   │   └── feature_keys.dart
│   └── utils/
│       ├── date_utils.dart
│       ├── string_utils.dart
│       ├── collection_utils.dart
│       └── result_utils.dart
├── features/
│   ├── dashboard/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   ├── repositories/
│   │   │   │   └── dashboard_repository.dart
│   │   │   └── usecases/
│   │   │       ├── get_dashboard_summary.dart
│   │   │       └── get_alerts.dart
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   ├── dto/
│   │   │   ├── mappers/
│   │   │   └── repositories/
│   │   │       └── dashboard_repository_impl.dart
│   │   └── presentation/
│   │       ├── pages/
│   │       │   └── dashboard_page.dart
│   │       ├── widgets/
│   │       │   ├── summary_card.dart
│   │       │   └── alert_list.dart
│   │       └── providers/
│   │           └── dashboard_providers.dart
│   ├── products/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── product.dart
│   │   │   │   ├── category.dart
│   │   │   │   ├── unit.dart
│   │   │   │   └── product_image.dart
│   │   │   ├── repositories/
│   │   │   │   ├── product_repository.dart
│   │   │   │   ├── category_repository.dart
│   │   │   │   └── unit_repository.dart
│   │   │   ├── value_objects/
│   │   │   └── usecases/
│   │   │       ├── get_products.dart
│   │   │       ├── get_product_by_id.dart
│   │   │       ├── create_product.dart
│   │   │       ├── update_product.dart
│   │   │       ├── delete_product.dart
│   │   │       ├── get_categories.dart
│   │   │       ├── create_category.dart
│   │   │       ├── update_category.dart
│   │   │       ├── get_units.dart
│   │   │       └── create_unit.dart
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   ├── product_local_datasource.dart
│   │   │   │   ├── category_local_datasource.dart
│   │   │   │   └── unit_local_datasource.dart
│   │   │   ├── dto/
│   │   │   │   ├── product_dto.dart
│   │   │   │   ├── category_dto.dart
│   │   │   │   └── unit_dto.dart
│   │   │   ├── mappers/
│   │   │   │   ├── product_mapper.dart
│   │   │   │   ├── category_mapper.dart
│   │   │   │   └── unit_mapper.dart
│   │   │   └── repositories/
│   │   │       ├── product_repository_impl.dart
│   │   │       ├── category_repository_impl.dart
│   │   │       └── unit_repository_impl.dart
│   │   └── presentation/
│   │       ├── pages/
│   │       │   ├── products_page.dart
│   │       │   ├── product_detail_page.dart
│   │       │   ├── categories_page.dart
│   │       │   └── units_page.dart
│   │       ├── widgets/
│   │       │   ├── product_card.dart
│   │       │   ├── product_form.dart
│   │       │   ├── category_chip.dart
│   │       │   └── unit_selector.dart
│   │       └── providers/
│   │           ├── products_providers.dart
│   │           ├── categories_providers.dart
│   │           └── units_providers.dart
│   ├── categories/
│   │   (similar a products; subconjunto si se comparte tabla)
│   ├── units/
│   │   (similar; puede ser solo domain + data si UI es parte de products)
│   ├── exchange_rates/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── currency.dart
│   │   │   │   └── exchange_rate.dart
│   │   │   ├── repositories/
│   │   │   │   └── exchange_rate_repository.dart
│   │   │   └── usecases/
│   │   │       ├── get_currencies.dart
│   │   │       ├── get_rate_history.dart
│   │   │       ├── get_current_rate.dart
│   │   │       └── record_exchange_rate.dart
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   └── exchange_rate_local_datasource.dart
│   │   │   ├── dto/
│   │   │   │   ├── currency_dto.dart
│   │   │   │   └── exchange_rate_dto.dart
│   │   │   ├── mappers/
│   │   │   │   ├── currency_mapper.dart
│   │   │   │   └── exchange_rate_mapper.dart
│   │   │   └── repositories/
│   │   │       └── exchange_rate_repository_impl.dart
│   │   └── presentation/
│   │       ├── pages/
│   │       │   ├── exchange_rates_page.dart
│   │       │   └── record_rate_page.dart
│   │       ├── widgets/
│   │       │   ├── rate_history_list.dart
│   │       │   └── rate_form.dart
│   │       └── providers/
│   │           └── exchange_rates_providers.dart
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
├── shared/
│   ├── components/
│   │   ├── buttons/
│   │   │   ├── primary_button.dart
│   │   │   ├── secondary_button.dart
│   │   │   ├── icon_button.dart
│   │   │   └── fab.dart
│   │   ├── inputs/
│   │   │   ├── text_field.dart
│   │   │   ├── number_field.dart
│   │   │   ├── money_field.dart
│   │   │   ├── dropdown_field.dart
│   │   │   ├── date_picker_field.dart
│   │   │   └── search_field.dart
│   │   ├── layout/
│   │   │   ├── page_scaffold.dart
│   │   │   ├── section_header.dart
│   │   │   ├── card.dart
│   │   │   ├── divider.dart
│   │   │   ├── spacing.dart
│   │   │   └── responsive_grid.dart
│   │   ├── feedback/
│   │   │   ├── loading_indicator.dart
│   │   │   ├── empty_state.dart
│   │   │   ├── error_state.dart
│   │   │   ├── snackbar.dart
│   │   │   ├── dialog.dart
│   │   │   └── toast.dart
│   │   ├── navigation/
│   │   │   ├── app_bar.dart
│   │   │   ├── bottom_nav.dart
│   │   │   ├── drawer.dart
│   │   │   └── breadcrumbs.dart
│   │   ├── data_display/
│   │   │   ├── data_table.dart
│   │   │   ├── list_tile.dart
│   │   │   ├── avatar.dart
│   │   │   ├── badge.dart
│   │   │   └── chip.dart
│   │   └── forms/
│   │       ├── form_field_wrapper.dart
│   │       ├── validation_message.dart
│   │       └── submit_bar.dart
│   ├── formatters/
│   │   ├── money_formatter.dart
│   │   ├── number_formatter.dart
│   │   ├── date_formatter.dart
│   │   ├── quantity_formatter.dart
│   │   └── percentage_formatter.dart
│   ├── validators/
│   │   ├── required_validator.dart
│   │   ├── number_validator.dart
│   │   ├── money_validator.dart
│   │   ├── email_validator.dart
│   │   ├── url_validator.dart
│   │   └── length_validator.dart
│   ├── extensions/
│   │   ├── build_context_extensions.dart
│   │   ├── string_extensions.dart
│   │   ├── datetime_extensions.dart
│   │   ├── iterable_extensions.dart
│   │   └── color_extensions.dart
│   └── constants/
│       ├── ui_constants.dart
│       ├── spacing.dart
│       ├── border_radius.dart
│       ├── durations.dart
│       └── breakpoints.dart
```

**Nota:** Este árbol es la convención de destino. No se crean directorios vacíos: cada carpeta y archivo aparece cuando existe código con esa responsabilidad.

---

## 4. Límites de cada feature

### 4.1 Definición de feature

Una **feature** es una unidad modular que encapsula una capacidad de negocio completa, con:

1. **Contrato público** (`domain/repositories/*.dart` + `domain/usecases/*.dart` + `domain/entities/*.dart` + `domain/value_objects/*.dart`)
2. **Implementación privada** (`data/`: datasources, DTOs, mappers, repository impls)
3. **Presentación** (`presentation/`: pages, widgets, providers)

### 4.2 Tabla de features y sus límites

| Feature | Entidades/Value Objects principales | Contratos de repositorio (públicos) | Casos de uso públicos | Integraciones aprobadas (consume contratos de) |
|---|---|---|---|---|
| `dashboard` | DashboardSummary, Alert | DashboardRepository | GetDashboardSummary, GetAlerts | products, inventory, orders, finance, exchange_rates |
| `products` | Product, Category, Unit, ProductImage | ProductRepository, CategoryRepository, UnitRepository | GetProducts, CreateProduct, UpdateProduct, DeleteProduct, GetCategories, CreateCategory, UpdateCategory, GetUnits, CreateUnit | — |
| `categories` | (subconjunto de products) | (ver products) | (ver products) | — |
| `units` | (ver products) | (ver products) | (ver products) | — |
| `exchange_rates` | Currency, ExchangeRate | ExchangeRateRepository | GetCurrencies, GetRateHistory, GetCurrentRate, RecordExchangeRate | — |
| `suppliers` | Supplier, Store | SupplierRepository, StoreRepository | GetSuppliers, CreateSupplier, GetStores, CreateStore | purchases |
| `purchases` | Purchase, PurchaseItem, PurchasePrice | PurchaseRepository | GetPurchases, GetPurchaseById, RecordPurchase, ConfirmPurchase, GetPurchasePrices, RecordPurchasePrice | inventory, exchange_rates, suppliers |
| `competitors` | Competitor, CompetitorPrice | CompetitorRepository | GetCompetitors, CreateCompetitor, GetCompetitorPrices, RecordCompetitorPrice | pricing |
| `pricing` | ProductPrice, PricingConfiguration | PricingConfigurationRepository | GetConfiguration, SaveConfiguration, GetPriceHistory, SaveProductPrice, RecalculatePrices | exchange_rates, purchases, products |
| `combos` | Combo, ComboItem | ComboRepository | GetCombos, GetComboById, CreateCombo, UpdateCombo, SetComboActive, RecalculateComboCost, CheckAvailability | products, inventory, pricing |
| `inventory` | Stock, StockMovement | StockRepository | GetStock, GetMovements, RecordMovement, GetLowStock | purchases, orders, combos |
| `customers` | Customer | CustomerRepository | GetCustomers, GetCustomerById, CreateCustomer, UpdateCustomer | orders |
| `orders` | Order, OrderItem | OrderRepository | GetOrders, GetOrderById, CreateOrder, ConfirmOrder, CancelOrder, GetOrderItems | inventory, products, customers, payments, deliveries |
| `payments` | Payment, PaymentAllocation | PaymentRepository | GetPayments, RecordPayment, AllocatePayment, GetPendingBalance | orders, finance |
| `deliveries` | DeliveryZone, Delivery | DeliveryRepository | GetDeliveries, CreateDelivery, UpdateDeliveryStatus, GetDeliveryZones | orders |
| `finance` | Expense, CashRegister, CashMovement, AuditLog | FinanceRepository | GetExpenses, RecordExpense, GetCashRegister, GetCashMovements, RecordCashMovement, GetAuditLog | orders, payments |
| `profitability` | ProfitabilityReport | ProfitabilityRepository | GetProductProfitability, GetComboProfitability, GetProfitabilitySummary | orders, purchases, products, combos |
| `reports` | ReportConfig, ExportResult | ReportsRepository | GenerateReport, ExportReport, GetReportTemplates | finance, inventory, orders, products |
| `settings` | AppSettings | AppSettingsRepository | GetSettings, UpdateSettings, Backup, Restore | core/backup, core/database |

### 4.3 Criterios para compartir código entre features

| Situación | Acción |
|---|---|
| Misma entidad/VO aparece en ≥2 features | Mover a `core/` si es capacidad técnica pura (Money, Unit, RoundingPolicy); mantener en cada feature si la semántica difiere. |
| Mismo caso de uso invocado desde ≥2 features | Extraer a un **servicio de aplicación** en `app/services/` o crear caso de uso en la feature propietaria y consumir su contrato. |
| Mismo widget visual en ≥2 features | Extraer a `shared/components/` **solo si** no contiene lógica de negocio y la responsabilidad es estable. |
| Mismo formatter/validator en ≥2 features | Extraer a `shared/formatters/` o `shared/validators/`. |
| Mismo cálculo comercial en ≥2 features | Mover a `core/business_engine/` (puro Dart, testeable sin Flutter). |

**Regla:** La extracción se hace **bajo demanda**, no por anticipado. La primera implementación puede quedarse dentro de la feature.

---

## 5. Core vs Feature: qué va dónde

### 5.1 `lib/core/` — Capacidades técnicas transversales (Dart puro)

| Subdirectorio | Responsabilidad | Ejemplos de contenido | ¿Importa features? |
|---|---|---|---|
| `database/` | Instancia única Drift, tablas, DAOs, converters, migraciones | `AppDatabase`, `*Dao`, `*Converter`, `MigrationV1` | No |
| `business_engine/` | Cálculos comerciales compartidos, sin framework | `CurrencyConverter`, `PurchaseCostCalculator`, `ProductPricingEngine`, `ProfitCalculator`, `RoundingEngine` | No |
| `money/` | Representación y operaciones monetarias (Decimal) | `Money`, `MoneyOperations` | No |
| `units/` | Normalización y conversión de unidades | `Unit`, `UnitConverter`, `UnitFamilies` | No |
| `backup/` | Creación, validación, exportación, restauración | `BackupService`, `BackupManifest`, `ExportImport` | No |
| `storage/` | Acceso a directorios privados del dispositivo | `StorageService`, `Paths` | No |
| `errors/` | Taxonomía de errores, `Either<Failure, T>` | `Failure`, `Either`, `ErrorCodes`, `ErrorTranslator` | No |
| `logging/` | Registro técnico sin datos sensibles | `Logger`, `LogLevels` | No |
| `constants/` | Constantes técnicas transversales | `AppConstants`, `DatabaseConstants`, `FeatureKeys` | No |
| `utils/` | Utilidades generales sin lógica de negocio | `DateUtils`, `StringUtils`, `CollectionUtils` | No |

**Invariante:** `core/` **nunca** importa `features/`. Cualquier dependencia hacia features indica una violación arquitectónica.

### 5.2 `lib/shared/` — Elementos de presentación y apoyo visual

| Subdirectorio | Responsabilidad | Ejemplos de contenido | ¿Contiene lógica de negocio? |
|---|---|---|---|
| `components/` | Widgets visuales reutilizables | `PrimaryButton`, `MoneyField`, `DataTable`, `EmptyState`, `AppBar` | No |
| `formatters/` | Formato de salida para UI | `MoneyFormatter`, `DateFormatter`, `QuantityFormatter` | No |
| `validators/` | Validación de entrada de formularios | `RequiredValidator`, `MoneyValidator`, `NumberValidator` | No (solo sintaxis/formato) |
| `extensions/` | Extensions de tipos de uso general | `BuildContextExtensions`, `StringExtensions` | No |
| `constants/` | Constantes de UI/UX | `Spacing`, `BorderRadius`, `Durations`, `Breakpoints` | No |

**Invariante:** `shared/` **nunca** importa `features/`, `core/business_engine/`, `core/money/`, `core/units/`, DAOs, Drift, ni reglas de negocio.

### 5.3 `lib/app/` — Composición global

| Archivo/Carpeta | Responsabilidad |
|---|---|
| `app.dart` | `MaterialApp.router` con tema, router y providers globales |
| `bootstrap.dart` | Inicialización: Drift, secure storage, logging, error handling |
| `router/` | `AppRouter` (GoRouter), `Routes`, `RoutePaths` |
| `theme/` | `AppTheme`, `ColorScheme`, `Typography` (Material 3) |
| `providers/` | `AppProviders` (providers globales: database, settings, theme), `GlobalProviders` |

**Invariante:** `app/` compone; **no reemplaza** capas internas de features. Los providers de feature viven en `features/<feature>/presentation/providers/`.

---

## 6. Convenciones de nombres

### 6.1 Archivos y clases

| Tipo | Convención | Ejemplo |
|---|---|---|
| Archivo Dart | `snake_case.dart` | `product_repository.dart` |
| Clase/Interface | `PascalCase` | `ProductRepository` |
| Interface de repositorio | `<Entity>Repository` | `ProductRepository` |
| Implementación de repositorio | `<Entity>RepositoryImpl` | `ProductRepositoryImpl` |
| Datasource | `<Entity><Source>Datasource` | `ProductLocalDatasource` |
| DTO | `<Entity>Dto` | `ProductDto` |
| Mapper | `<Entity>Mapper` | `ProductMapper` |
| Entidad de dominio | `PascalCase` (sustantivo) | `Product`, `ExchangeRate` |
| Value Object | `PascalCase` (sustantivo) | `Money`, `Quantity`, `RoundingPolicy` |
| Caso de uso | `<Verb><Noun>` (verbo + sustantivo) | `GetProducts`, `CreateProduct`, `ConfirmPurchase` |
| Provider (Riverpod) | `<feature>Providers` / `<entity>Provider` | `productsProviders`, `productProvider` |
| Widget de presentación | `<Nombre>Widget` o `<Nombre>Page` | `ProductCard`, `ProductsPage` |
| Constantes | `SCREAMING_SNAKE_CASE` | `DEFAULT_PROFIT_PCT` |
| Variables/parámetros | `camelCase` | `productId`, `cupSurcharge` |

### 6.2 Nombres de paquetes (imports)

```dart
// Core (puro Dart)
import 'package:mercatto_core/money/money.dart';
import 'package:mercatto_core/business_engine/pricing/product_pricing_engine.dart';
import 'package:mercatto_core/errors/either.dart';

// Feature (domain contracts)
import 'package:mercatto/features/products/domain/repositories/product_repository.dart';
import 'package:mercatto/features/products/domain/usecases/get_products.dart';
import 'package:mercatto/features/products/domain/entities/product.dart';

// Feature (data - solo dentro de la misma feature)
import 'package:mercatto/features/products/data/datasources/product_local_datasource.dart';
import 'package:mercatto/features/products/data/dto/product_dto.dart';
import 'package:mercatto/features/products/data/mappers/product_mapper.dart';
import 'package:mercatto/features/products/data/repositories/product_repository_impl.dart';

// Feature (presentation)
import 'package:mercatto/features/products/presentation/pages/products_page.dart';
import 'package:mercatto/features/products/presentation/widgets/product_card.dart';
import 'package:mercatto/features/products/presentation/providers/products_providers.dart';

// Shared (UI)
import 'package:mercatto/shared/components/inputs/money_field.dart';
import 'package:mercatto/shared/formatters/money_formatter.dart';
import 'package:mercatto/shared/validators/money_validator.dart';

// App (composición)
import 'package:mercatto/app/router/app_router.dart';
import 'package:mercatto/app/theme/app_theme.dart';
```

> **Nota:** Los imports de `core/` usan el paquete virtual `mercatto_core/` (configurado en `pubspec.yaml` con `publish_to: none` y path local). Los imports de features usan paths relativos o `package:mercatto/features/...`.

### 6.3 Estructura de carpetas por feature

```
features/<feature_name>/
├── domain/
│   ├── entities/          # Entidades y value objects del dominio
│   ├── repositories/      # CONTRATOS (abstract class) — API pública
│   ├── value_objects/     # VOs específicos de la feature
│   └── usecases/          # Casos de uso — API pública
├── data/
│   ├── datasources/       # Fuentes de datos (local/remote)
│   ├── dto/               # Data Transfer Objects
│   ├── mappers/           # DTO ↔ Domain entity
│   └── repositories/      # IMPLEMENTACIONES — privadas
└── presentation/
    ├── pages/             # Pantallas completas
    ├── widgets/           # Widgets específicos de la feature
    └── providers/         # Riverpod providers de la feature
```

**Regla:** `domain/` es la **única** API pública de la feature. `data/` y `presentation/` son detalles de implementación.

---

## 7. Prevención de dependencias circulares

### 7.1 Regla de dirección única

```text
features/A/domain  →  features/B/domain  (contrato público)
         ↓                    ↑
features/A/data        features/B/data
         ↓                    ↑
features/A/presentation  features/B/presentation
```

- **Permitido:** `features/A/domain` importa contratos de `features/B/domain`.
- **Prohibido:** `features/A/data` importa `features/B/data`, `features/B/presentation`, o DAOs de B.
- **Prohibido:** `features/A/domain` importa `features/B/data`, `features/B/presentation`.
- **Prohibido:** Ciclos `A → B → A` a cualquier nivel.

### 7.2 Mecanismos de enforcement

1. **Análisis estático en CI:** Regla `depend_on_referenced_packages` + lint personalizado que prohíbe imports de `features/*/data/` y `features/*/presentation/` desde otras features.
2. **Convención de imports:** Solo `domain/` es importable entre features. Cualquier import de `data/` o `presentation/` de otra feature rompe el build.
3. **Tests de arquitectura:** Test automatizado que verifica el grafo de dependencias (ver P00-T07).

### 7.3 Patrones para romper ciclos potenciales

| Ciclo potencial | Solución |
|---|---|
| `purchases` necesita `inventory` y `inventory` necesita `purchases` | `purchases` consume `InventoryRepository` (contrato). `inventory` **no** conoce `purchases`. El caso de uso `ConfirmPurchase` orquesta. |
| `orders` necesita `inventory` (reservar) e `inventory` necesita `orders` (liberar) | `orders` consume `StockRepository.reserve()` y `StockRepository.release()`. `inventory` no conoce `orders`. |
| `pricing` y `purchases` se necesitan mutuamente | `pricing` consume `PurchaseRepository.getHistoricalCost()`. `purchases` **no** consume pricing. El recálculo lo dispara un caso de uso de pricing o un servicio de aplicación. |
| `dashboard` quiere todo | `dashboard` solo consume **casos de uso de resumen** expuestos por cada feature (`GetDashboardSummary`), nunca repositorios ni entidades completas. |

---

## 8. Comunicación entre features: guía práctica

### 8.1 Flujo estándar

```dart
// En features/purchases/domain/usecases/confirm_purchase.dart
class ConfirmPurchase {
  final PurchaseRepository purchaseRepository;
  final StockRepository stockRepository; // CONTRATO de inventory/domain

  ConfirmPurchase(this.purchaseRepository, this.stockRepository);

  Future<Either<Failure, void>> call(String purchaseId) async {
    final purchase = await purchaseRepository.getPurchaseById(purchaseId);
    // ... validaciones ...
    
    // Una transacción: confirma compra + registra movimientos de stock
    return purchaseRepository.confirmPurchase(purchaseId).then((_) {
      for (final item in purchase.items) {
        stockRepository.recordMovement(StockMovement(
          productId: item.productId,
          quantity: item.quantity,
          type: StockMovementType.entryByPurchase,
          movementDate: DateTime.now(),
          reason: 'Compra confirmada: $purchaseId',
          originDocumentType: 'purchase',
          originDocumentId: purchaseId,
          unitCost: item.unitCost,
        ));
      }
      return right(null);
    });
  }
}
```

### 8.2 Qué NO hacer

```dart
// ❌ MAL: Importa implementación de otra feature
import 'package:mercatto/features/inventory/data/repositories/stock_repository_impl.dart';
import 'package:mercatto/features/inventory/data/datasources/stock_local_datasource.dart';
import 'package:mercatto/features/inventory/data/dto/stock_dto.dart';

// ❌ MAL: Importa DAO de otra feature
import 'package:mercatto/core/database/daos/inventory_dao.dart';

// ❌ MAL: Accede a tabla directamente
// await database.into(stock).insert(...);
```

### 8.3 Qué SÍ hacer

```dart
// ✅ BIEN: Importa solo el contrato de dominio
import 'package:mercatto/features/inventory/domain/repositories/stock_repository.dart';
import 'package:mercatto/features/inventory/domain/entities/stock_movement.dart';
```

---

## 9. Extracción a Shared: criterios y proceso

### 9.1 Cuándo extraer a `shared/components/`

| Criterio | Obligatorio |
|---|---|
| El componente se usa en ≥2 features | Sí |
| No contiene lógica de negocio (solo UI/presentación) | Sí |
| La API es estable (no cambia cada sprint) | Sí |
| Tiene una responsabilidad única y clara | Sí |
| Está documentado con ejemplo de uso | Sí |

### 9.2 Proceso de extracción

1. **Identificar** la repetición real (no anticipada).
2. **Mover** el código a `shared/components/<categoria>/<nombre>.dart`.
3. **Actualizar** imports en las features consumidoras.
4. **Añadir** test de widget en `test/shared/components/`.
5. **Documentar** en `shared/components/README.md` (propósito, props, ejemplo).

### 9.3 Qué NUNCA va en Shared

- Lógica de negocio, cálculos, reglas, validaciones comerciales.
- Acceso a base de datos, DAOs, repositorios, Drift.
- Entidades de dominio, value objects de negocio.
- Providers de Riverpod que contienen estado de negocio.
- Navegación (GoRouter) — solo componentes de UI de navegación (AppBar, BottomNav).

---

## 10. Convenciones de responsabilidades por capa

### 10.1 Domain (por feature)

| Responsabilidad | Qué incluye | Qué excluye |
|---|---|---|
| Entidades | Clases inmutables con invariantes (`Product`, `Purchase`) | DTOs, anotaciones Drift, JSON serialization |
| Value Objects | `Money`, `Quantity`, `RoundingPolicy` específicos | Formatter, validadores de UI |
| Repositorios (contratos) | `abstract class ProductRepository { Future<List<Product>> getProducts(); }` | Implementaciones, DAOs, SQL |
| Casos de uso | `GetProducts`, `ConfirmPurchase`, `RecalculatePrices` | Widgets, providers, navegación |
| Servicios de dominio | Lógica que no encaja en una entidad (ej. `PricingEngine`) | Infraestructura, I/O |

### 10.2 Data (por feature)

| Responsabilidad | Qué incluye | Qué excluye |
|---|---|---|
| Datasources | `ProductLocalDatasource` (usa DAOs de core) | Lógica de negocio |
| DTOs | `ProductDto` (mapea tabla Drift ↔ entidad) | Entidades de dominio |
| Mappers | `ProductMapper.toEntity(dto)`, `toDto(entity)` | Reglas de negocio |
| Repositorios (impl) | `ProductRepositoryImpl` implementa `ProductRepository` | UI, providers |

### 10.3 Presentation (por feature)

| Responsabilidad | Qué incluye | Qué excluye |
|---|---|---|
| Pages | `ProductsPage`, `ProductDetailPage` | Lógica de negocio, SQL |
| Widgets | `ProductCard`, `ProductForm`, `CategoryChip` | DAOs, repositorios, Drift |
| Providers | `productsProviders.dart` (Riverpod) | Implementaciones de Data directas |

---

## 11. Checklist de cumplimiento (normativo para P00-T06)

Antes de aprobar una implementación que afecte la arquitectura de componentes:

- [ ] Cada feature expone **solo** `domain/` como API pública.
- [ ] `features/*/presentation/` no importa `features/*/data/`, Drift, DAOs, SQL.
- [ ] `features/*/domain/` no importa Flutter, Riverpod, Drift, `app/`, `data/`, `presentation/`.
- [ ] `features/*/data/` implementa contratos de `domain/`; no expone DAOs ni DTOs fuera de la feature.
- [ ] Las features se comunican **solo** mediante contratos de `domain/` (repositorios, casos de uso).
- [ ] No existen imports de `features/*/data/` o `features/*/presentation/` desde otras features.
- [ ] No existen dependencias circulares entre features (verifica con test de arquitectura).
- [ ] `core/` no importa `features/`.
- [ ] `shared/` no importa `features/`, `core/business_engine/`, `core/money/`, `core/units/`, DAOs, Drift.
- [ ] `app/` compone providers y router; no reemplaza capas internas de features.
- [ ] Los cálculos comerciales compartidos están en `core/business_engine/` (Dart puro).
- [ ] `Money`, `Unit`, `RoundingPolicy` y VOs técnicos están en `core/`.
- [ ] Componentes visuales reutilizables están en `shared/components/` (extraídos por repetición real).
- [ ] Formatters y validadores de UI están en `shared/formatters/` y `shared/validators/`.
- [ ] Convenciones de nombres (sección 6) se respetan en archivos, clases, imports.
- [ ] Estructura de carpetas por feature (sección 6.3) se respeta.

---

## 12. Trazabilidad de aceptación (P00-T06)

| Criterio de aceptación | Secciones de este documento |
|---|---|
| Definir los límites de cada feature y los criterios para compartir componentes. | Secciones 4, 9 |
| Establecer qué elementos pertenecen a Core y cuáles deben permanecer dentro de una feature. | Secciones 5, 10 |
| Evitar dependencias circulares y componentes compartidos que concentren lógica de negocio. | Secciones 7, 9.3 |
| Documentar convenciones de nombres, estructura de carpetas y responsabilidades. | Secciones 6, 8, 10 |

---

## 13. Decisiones abiertas (para P00-T07/P00-T08)

- Ubicación final de `Either<Failure, T>`: `core/errors/` vs `shared/` (actualmente en `core/errors/`).
- Paquete virtual `mercatto_core`: configuración exacta en `pubspec.yaml` y `analysis_options.yaml`.
- Lint personalizado para enforcement de imports entre features (implementación en CI).
- Test de arquitectura automatizado que valida el grafo de dependencias.
- Estrategia de versionado de contratos de dominio entre features (semver interno).

---

**End of document.**