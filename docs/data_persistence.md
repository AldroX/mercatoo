# Data Persistence Strategy — mercatto

**Project:** mercatto — commercial management Flutter application
**Task:** P00-T04 — Esquema y modelo entidad-relación, tablas Drift, restricciones, migraciones versionadas, representación decimal persistente y estrategia de respaldos.
**Status:** Design document (P00, pre-implementation)
**Layer relationship:** Domain contracts (`features/*/domain/repositories/`) → Data implementations (`features/*/data/repositories/`) using Drift/SQLite (`lib/core/database/`)

---

## 1. Purpose and scope

This document defines the **data persistence strategy** for `mercatto`. It is the technical design artifact for task **P00-T04** and the entry condition (gate) before starting P01+ functional implementation.

It formalizes:

- Persistence architecture: Drift over SQLite, single database instance, Android private directory, source of truth.
- Database schema: tables, columns, types, UUID primary keys, foreign keys, integrity constraints, indexes, mapped from domain entities (docs/domain_model.md).
- Drift layer design: `AppDatabase`, Drift tables, DAOs, DTOs, mappers, type converters (especially Decimal/Money).
- Decimal strategy: money and quantities stored and calculated without `double`.
- Migration strategy: `schemaVersion`, non-destructive migrations, existing-data compatibility, testing from prior versions.
- Backup strategy: local backups + export to external storage, `backup.zip` structure, `manifest.json`, WAL-safe copy, restore flow.
- Relationship to Domain layer: repository contracts owned by Domain, implementations in Data.

Source requirements: `PROMPT_MAESTRO.MD` §5, §6, §7, §9, §10. Domain model: `docs/domain_model.md`. Architecture: `docs/target_architecture.md`.

Language: English. The deliverable file is `docs/data_persistence.md`.

---

## 2. Persistence architecture overview

### 2.1 Data layer stack

| Concern | Technology | Role |
|---|---|---|
| Embedded database engine | SQLite (via Drift) | Local, relational, transactional storage |
| Persistence access layer | Drift | Typed table definitions, DAOs, type converters, migrations, transactions |
| Directory access | `path_provider` (planned) | Android private application directory |
| Decimal arithmetic | `decimal` package (planned) | Exact money/quantity/rate arithmetic, no binary floating point |
| File packaging | `dart:io` + `archive` (planned) | `backup.zip` creation/extraction |
| File selection | `file_picker` (planned) | External storage export/import |

No backend, no Firebase, no Supabase, no remote API, no cloud sync (`PROMPT_MAESTRO.MD` §2, §5). All data remains on the device.

### 2.2 Single database instance

- One `AppDatabase` instance managed by the app for the entire process lifetime.
- Located in the Android private directory (`getApplicationDocumentsDirectory()` or equivalent private path), not shared storage.
- Accessed only through Drift DAOs; never through raw SQL from Presentation or Domain.
- Foreign keys enforced (`PRAGMA foreign_keys = ON`, enabled by Drift).
- `PRAGMA journal_mode = WAL` for concurrent read/write performance; backups respect WAL consistency (section 7).

### 2.3 Source of truth

The local SQLite database is the **single source of truth** for all commercial data. Presentation reads/writes only through repository contracts owned by Domain and implemented in Data. Domain never imports Flutter, Riverpod, or Drift (`docs/domain_model.md` §2.2).

### 2.4 Dependency direction

```
Presentation (features/*/presentation/)
    ↓ uses
Domain contracts (features/*/domain/repositories/)
    ↓ implemented by
Data (features/*/data/repositories/ + Drift DAOs)
    ↓ uses
Core database (lib/core/database/) → Drift/SQLite
```

Dependencies always point toward contracts and stable policies. Domain and Core never depend on `features/`.

---

## 3. Database schema

### 3.1 Naming and type conventions

| Element | Convention |
|---|---|
| Primary keys | `id TEXT PRIMARY KEY` — UUID v4 string generated in Dart (`const Uuid().v4()`), never auto-increment integer |
| Foreign keys | `..._id TEXT NOT NULL REFERENCES <table>(id)`; `ON DELETE CASCADE` only for owned child lines (items, images, movements), `ON DELETE RESTRICT` / nullable for reference lookups |
| Timestamps | `created_at INTEGER NOT NULL` and `updated_at INTEGER NOT NULL` — DateTime stored as UTC milliseconds since epoch (Drift native DateTime support) |
| Money | Composite pair: `<name>_amount TEXT NOT NULL` (Decimal as text) + `<name>_currency_id TEXT NOT NULL REFERENCES currencies(id)`; reconstructed into `Money` by the mapper |
| Decimal quantities/rates | `TEXT` column storing the Decimal string; converted with a Drift `TypeConverter<Decimal, String>` |
| Booleans | `INTEGER NOT NULL` (0/1) |
| Nullable FKs | `TEXT` nullable, `REFERENCES ... ON DELETE SET NULL` where the parent is optional |
| Integrity | `NOT NULL`, `UNIQUE`, `CHECK`, and `REFERENCES` constraints declared in Drift table definitions |

**Rule (§6.1 PROMPT_MAESTRO.MD / domain_model.md §6.1):** Decimal columns are stored as TEXT. SQL must never aggregate (`SUM`, `AVG`), order (`ORDER BY`), or compare Decimal text columns as if they were numeric. All monetary/quantity computation happens in Dart with the `decimal` package.

### 3.2 Table definitions

The schema maps the 12 aggregates / 30+ entities from `docs/domain_model.md` §3. All identifiers are UUID strings. All monetary attributes use the `Money` composite representation (`_amount` TEXT + `_currency_id` FK).

#### 3.2.1 Settings aggregate

**`app_settings`** (singleton, exactly one row)

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY, UUID (singleton row) |
| cup_surcharge_amount | TEXT | NO | Decimal text, ≥ 0 |
| cup_surcharge_currency_id | TEXT | NO | FK → currencies(id) |
| default_product_profit_pct | TEXT | NO | Decimal text, CHECK (0 ≤ value ≤ 100) |
| default_combo_profit_pct | TEXT | NO | Decimal text, CHECK (0 ≤ value ≤ 100) |
| rounding_policy | TEXT | NO | Serialized RoundingPolicy (JSON) |
| max_competitor_price_age_days | INTEGER | NO | ≥ 0 |
| updated_at | INTEGER | NO | DateTime ms |

#### 3.2.2 Currency and exchange aggregate

**`currencies`**

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| code | TEXT | NO | UNIQUE, ISO code: CUP, USD, EUR, USDT |
| name | TEXT | NO | |
| is_base | INTEGER | NO | 0/1, only CUP = 1 |
| symbol | TEXT | NO | |
| decimals | INTEGER | NO | Display decimals |
| created_at | INTEGER | NO | DateTime ms |

**`exchange_rates`** (full history; current = last recorded per pair)

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| from_currency_id | TEXT | NO | FK → currencies(id) |
| to_currency_id | TEXT | NO | FK → currencies(id) |
| rate_amount | TEXT | NO | Decimal text (1 from = rate to) |
| rate_currency_id | TEXT | NO | FK → currencies(id) (target currency) |
| recorded_at | INTEGER | NO | DateTime ms |
| is_current | INTEGER | NO | 0/1; at most one `true` per (from, to) pair |

Indexes: `(from_currency_id, to_currency_id, recorded_at)`, partial unique index on `is_current = 1` per pair.

#### 3.2.3 Catalog aggregate

**`categories`** (hierarchical via parentId)

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| name | TEXT | NO | |
| parent_id | TEXT | YES | FK → categories(id), ON DELETE SET NULL |
| created_at | INTEGER | NO | DateTime ms |

Index: `parent_id`.

**`units`**

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| symbol | TEXT | NO | UNIQUE: und, g, kg, lb, ml, l |
| family | TEXT | NO | 'count', 'mass', 'volume' |
| conversion_factor_to_base_amount | TEXT | NO | Decimal text |
| conversion_factor_to_base_currency_id | TEXT | NO | FK → currencies(id) (base currency of store) |
| created_at | INTEGER | NO | DateTime ms |

Index: `family`, `symbol`.

**`products`**

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| name | TEXT | NO | |
| category_id | TEXT | YES | FK → categories(id), ON DELETE SET NULL |
| unit_id | TEXT | NO | FK → units(id) |
| is_basic | INTEGER | NO | 0/1 |
| stock_min_amount | TEXT | NO | Decimal text, ≥ 0 |
| stock_min_currency_id | TEXT | NO | FK → currencies(id) |
| min_profit_pct_amount | TEXT | YES | Decimal text, CHECK (0 ≤ value ≤ 100) |
| min_profit_pct_currency_id | TEXT | YES | FK → currencies(id) |
| created_at | INTEGER | NO | DateTime ms |
| updated_at | INTEGER | NO | DateTime ms |

Indexes: `category_id`, `unit_id`, `is_basic`, `name`, `created_at DESC`.

**`product_images`**

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| product_id | TEXT | NO | FK → products(id), ON DELETE CASCADE |
| path | TEXT | NO | Local file path |
| created_at | INTEGER | NO | DateTime ms |

Index: `product_id`.

#### 3.2.4 Purchase aggregate

**`purchases`** (real purchase; `PurchasePrice` is observation only — never mixed)

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| supplier_id | TEXT | YES | FK → suppliers(id), ON DELETE SET NULL |
| store_id | TEXT | YES | FK → stores(id), ON DELETE SET NULL |
| purchase_date | INTEGER | NO | DateTime ms |
| exchange_rate_id | TEXT | NO | FK → exchange_rates(id) (snapshot) |
| exchange_rate_snapshot_amount | TEXT | NO | Decimal text, rate at purchase time |
| exchange_rate_snapshot_currency_id | TEXT | NO | FK → currencies(id) |
| subtotal_amount | TEXT | NO | Decimal text |
| subtotal_currency_id | TEXT | NO | FK → currencies(id) |
| additional_expenses_amount | TEXT | NO | Decimal text |
| additional_expenses_currency_id | TEXT | NO | FK → currencies(id) |
| total_amount | TEXT | NO | Decimal text |
| total_currency_id | TEXT | NO | FK → currencies(id) |
| currency_id | TEXT | NO | FK → currencies(id) (purchase currency) |
| confirmed | INTEGER | NO | 0/1, default 0 |
| confirmed_at | INTEGER | YES | DateTime ms |
| notes | TEXT | YES | |
| created_at | INTEGER | NO | DateTime ms |
| updated_at | INTEGER | NO | DateTime ms |

Indexes: `purchase_date DESC`, `confirmed`, `supplier_id`, `store_id`.

**`purchase_items`**

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| purchase_id | TEXT | NO | FK → purchases(id), ON DELETE CASCADE |
| product_id | TEXT | NO | FK → products(id) |
| quantity_amount | TEXT | NO | Decimal text, > 0 |
| quantity_currency_id | TEXT | NO | FK → currencies(id) |
| unit_id | TEXT | NO | FK → units(id) |
| unit_cost_amount | TEXT | NO | Decimal text |
| unit_cost_currency_id | TEXT | NO | FK → currencies(id) |
| line_total_amount | TEXT | NO | Decimal text |
| line_total_currency_id | TEXT | NO | FK → currencies(id) |
| cost_snapshot_amount | TEXT | NO | Decimal text (historical acquisition cost, immutable) |
| cost_snapshot_currency_id | TEXT | NO | FK → currencies(id) |

Indexes: `purchase_id`, `product_id`.

**`purchase_prices`** (price observation at a commerce, not necessarily a real purchase)

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| product_id | TEXT | NO | FK → products(id) |
| store_id | TEXT | NO | FK → stores(id) |
| price_amount | TEXT | NO | Decimal text |
| price_currency_id | TEXT | NO | FK → currencies(id) |
| observed_at | INTEGER | NO | DateTime ms |
| is_purchase | INTEGER | NO | 0/1, default 0 |

Indexes: `product_id`, `store_id`, `observed_at`.

#### 3.2.5 Competitor aggregate

**`competitors`**

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| name | TEXT | NO | |
| address | TEXT | YES | |
| notes | TEXT | YES | |
| created_at | INTEGER | NO | DateTime ms |

**`competitor_prices`**

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| competitor_id | TEXT | NO | FK → competitors(id) |
| product_id | TEXT | NO | FK → products(id) |
| price_amount | TEXT | NO | Decimal text |
| price_currency_id | TEXT | NO | FK → currencies(id) |
| quantity_amount | TEXT | NO | Decimal text, > 0 |
| quantity_currency_id | TEXT | NO | FK → currencies(id) |
| unit_id | TEXT | NO | FK → units(id) |
| updated_at | INTEGER | NO | DateTime ms |
| created_at | INTEGER | NO | DateTime ms |

Indexes: `product_id`, `competitor_id`, `updated_at DESC`.

#### 3.2.6 Pricing aggregate

**`pricing_configurations`** (1:1 with product; manual vs automatic)

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| product_id | TEXT | NO | UNIQUE FK → products(id) |
| profit_pct_amount | TEXT | NO | Decimal text, CHECK (0 ≤ value ≤ 100) |
| profit_pct_currency_id | TEXT | NO | FK → currencies(id) |
| is_manual_price | INTEGER | NO | 0/1 |
| manual_price_cup_amount | TEXT | YES | Decimal text |
| manual_price_cup_currency_id | TEXT | YES | FK → currencies(id) |
| auto_price_cup_amount | TEXT | YES | Decimal text |
| auto_price_cup_currency_id | TEXT | YES | FK → currencies(id) |
| rounding_policy | TEXT | NO | Serialized RoundingPolicy (JSON) |
| updated_at | INTEGER | NO | DateTime ms |

**`product_prices`** (price history per currency; current = latest valid row)

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| product_id | TEXT | NO | FK → products(id) |
| price_amount | TEXT | NO | Decimal text |
| price_currency_id | TEXT | NO | FK → currencies(id) |
| valid_from | INTEGER | NO | DateTime ms |
| valid_to | INTEGER | YES | DateTime ms |
| source | TEXT | NO | 'auto' or 'manual' |
| created_at | INTEGER | NO | DateTime ms |

Indexes: `product_id`, `valid_from`, `source`.

#### 3.2.7 Combo aggregate

**`combos`**

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| name | TEXT | NO | |
| profit_pct_amount | TEXT | NO | Decimal text, CHECK (0 ≤ value ≤ 100) |
| profit_pct_currency_id | TEXT | NO | FK → currencies(id) |
| is_manual_price | INTEGER | NO | 0/1 |
| manual_price_cup_amount | TEXT | YES | Decimal text |
| manual_price_cup_currency_id | TEXT | YES | FK → currencies(id) |
| auto_price_cup_amount | TEXT | YES | Decimal text |
| auto_price_cup_currency_id | TEXT | YES | FK → currencies(id) |
| rounding_policy | TEXT | NO | Serialized RoundingPolicy (JSON) |
| active | INTEGER | NO | 0/1, default 1 |
| created_at | INTEGER | NO | DateTime ms |
| updated_at | INTEGER | NO | DateTime ms |

**`combo_items`**

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| combo_id | TEXT | NO | FK → combos(id), ON DELETE CASCADE |
| product_id | TEXT | NO | FK → products(id) |
| quantity_amount | TEXT | NO | Decimal text, > 0 |
| quantity_currency_id | TEXT | NO | FK → currencies(id) |
| unit_id | TEXT | NO | FK → units(id) |

Indexes: `combo_id`, `product_id`. Constraint: combo item unit must be compatible with product's unit (enforced in Domain/mapper, not SQL).

#### 3.2.8 Inventory aggregate

**`stock`** (materialized balance, 1:1 with product; reconcilable against movements)

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| product_id | TEXT | NO | UNIQUE FK → products(id) |
| quantity_on_hand_amount | TEXT | NO | Decimal text |
| quantity_on_hand_currency_id | TEXT | NO | FK → currencies(id) |
| reserved_quantity_amount | TEXT | NO | Decimal text, ≥ 0, default '0' |
| reserved_quantity_currency_id | TEXT | NO | FK → currencies(id) |
| updated_at | INTEGER | NO | DateTime ms |

Index: `product_id` (unique).

**`stock_movements`** (every stock change; immutable history)

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| product_id | TEXT | NO | FK → products(id) |
| quantity_amount | TEXT | NO | Decimal text (signed: positive = entry, negative = exit) |
| quantity_currency_id | TEXT | NO | FK → currencies(id) |
| type | TEXT | NO | entry_by_purchase, exit_by_sale, positive_adjustment, negative_adjustment, wastage, return |
| movement_date | INTEGER | NO | DateTime ms |
| reason | TEXT | NO | |
| origin_document_type | TEXT | YES | |
| origin_document_id | TEXT | YES | |
| unit_cost_amount | TEXT | YES | Decimal text |
| unit_cost_currency_id | TEXT | YES | FK → currencies(id) |
| created_at | INTEGER | NO | DateTime ms |

Indexes: `product_id`, `movement_date DESC`, `type`. CHECK constraint on `type` in the six allowed values.

#### 3.2.9 Customer and order aggregate

**`customers`**

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| name | TEXT | NO | |
| phone | TEXT | YES | |
| address | TEXT | YES | |
| notes | TEXT | YES | |
| created_at | INTEGER | NO | DateTime ms |

**`orders`** (prices frozen at confirmation)

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| customer_id | TEXT | NO | FK → customers(id) |
| order_date | INTEGER | NO | DateTime ms |
| status | TEXT | NO | draft, confirmed, cancelled, delivered |
| subtotal_amount | TEXT | NO | Decimal text |
| subtotal_currency_id | TEXT | NO | FK → currencies(id) |
| discount_amount | TEXT | NO | Decimal text |
| discount_currency_id | TEXT | NO | FK → currencies(id) |
| total_amount | TEXT | NO | Decimal text |
| total_currency_id | TEXT | NO | FK → currencies(id) |
| currency_id | TEXT | NO | FK → currencies(id) |
| prices_frozen | INTEGER | NO | 0/1, default 0 |
| confirmed_at | INTEGER | YES | DateTime ms |
| notes | TEXT | YES | |
| created_at | INTEGER | NO | DateTime ms |
| updated_at | INTEGER | NO | DateTime ms |

Indexes: `customer_id`, `status`, `order_date DESC`, `confirmed_at`.

**`order_items`** (snapshot of price and cost at confirmation; immutable)

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| order_id | TEXT | NO | FK → orders(id), ON DELETE CASCADE |
| product_id | TEXT | NO | FK → products(id) |
| combo_id | TEXT | YES | FK → combos(id) |
| quantity_amount | TEXT | NO | Decimal text, > 0 |
| quantity_currency_id | TEXT | NO | FK → currencies(id) |
| unit_id | TEXT | NO | FK → units(id) |
| unit_price_amount | TEXT | NO | Decimal text |
| unit_price_currency_id | TEXT | NO | FK → currencies(id) |
| line_total_amount | TEXT | NO | Decimal text |
| line_total_currency_id | TEXT | NO | FK → currencies(id) |
| cost_snapshot_amount | TEXT | NO | Decimal text (historical cost for real profit) |
| cost_snapshot_currency_id | TEXT | NO | FK → currencies(id) |

Indexes: `order_id`, `product_id`, `combo_id`.

#### 3.2.10 Payment aggregate

**`payments`**

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| order_id | TEXT | YES | FK → orders(id), ON DELETE SET NULL |
| payment_date | INTEGER | NO | DateTime ms |
| amount_amount | TEXT | NO | Decimal text |
| amount_currency_id | TEXT | NO | FK → currencies(id) |
| method | TEXT | NO | |
| notes | TEXT | YES | |
| created_at | INTEGER | NO | DateTime ms |

Indexes: `order_id`, `payment_date DESC`.

**`payment_allocations`**

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| payment_id | TEXT | NO | FK → payments(id), ON DELETE CASCADE |
| order_id | TEXT | NO | FK → orders(id) |
| amount_amount | TEXT | NO | Decimal text |
| amount_currency_id | TEXT | NO | FK → currencies(id) |
| allocated_at | INTEGER | NO | DateTime ms |

Indexes: `payment_id`, `order_id`.

#### 3.2.11 Delivery aggregate

**`delivery_zones`**

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| name | TEXT | NO | |
| shipping_cost_amount | TEXT | NO | Decimal text |
| shipping_cost_currency_id | TEXT | NO | FK → currencies(id) |
| active | INTEGER | NO | 0/1, default 1 |
| created_at | INTEGER | NO | DateTime ms |

**`deliveries`**

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| order_id | TEXT | NO | FK → orders(id) |
| zone_id | TEXT | NO | FK → delivery_zones(id) |
| delivery_date | INTEGER | YES | DateTime ms |
| status | TEXT | NO | pending, preparing, in_transit, delivered, cancelled |
| shipping_cost_amount | TEXT | NO | Decimal text |
| shipping_cost_currency_id | TEXT | NO | FK → currencies(id) |
| notes | TEXT | YES | |
| created_at | INTEGER | NO | DateTime ms |

Indexes: `order_id`, `zone_id`, `status`.

#### 3.2.12 Finance aggregate

**`expenses`**

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| concept | TEXT | NO | |
| amount_amount | TEXT | NO | Decimal text |
| amount_currency_id | TEXT | NO | FK → currencies(id) |
| expense_date | INTEGER | NO | DateTime ms |
| category | TEXT | YES | |
| notes | TEXT | YES | |
| created_at | INTEGER | NO | DateTime ms |

Indexes: `expense_date DESC`, `category`.

**`cash_registers`** (one per currency)

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| currency_id | TEXT | NO | FK → currencies(id) |
| opening_balance_amount | TEXT | NO | Decimal text |
| opening_balance_currency_id | TEXT | NO | FK → currencies(id) |
| current_balance_amount | TEXT | NO | Decimal text |
| current_balance_currency_id | TEXT | NO | FK → currencies(id) |
| opened_at | INTEGER | NO | DateTime ms |
| closed_at | INTEGER | YES | DateTime ms |
| status | TEXT | NO | open, closed |
| created_at | INTEGER | NO | DateTime ms |

Index: `currency_id` (unique per open register).

**`cash_movements`**

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| cash_register_id | TEXT | NO | FK → cash_registers(id) |
| movement_date | INTEGER | NO | DateTime ms |
| type | TEXT | NO | income, expense, conversion |
| amount_amount | TEXT | NO | Decimal text |
| amount_currency_id | TEXT | NO | FK → currencies(id) |
| reference_id | TEXT | YES | |
| notes | TEXT | YES | |
| created_at | INTEGER | NO | DateTime ms |

Indexes: `cash_register_id`, `movement_date DESC`, `type`.

**`audit_logs`** (standalone, references any entity by type + id)

| Column | Type | Null | Constraint |
|---|---|---|---|
| id | TEXT | NO | PRIMARY KEY UUID |
| entity_type | TEXT | NO | |
| entity_id | TEXT | NO | |
| action | TEXT | NO | create, update, delete |
| previous_values | TEXT | YES | JSON text |
| new_values | TEXT | YES | JSON text |
| changed_at | INTEGER | NO | DateTime ms |
| changed_by | TEXT | YES | |
| created_at | INTEGER | NO | DateTime ms |

Indexes: `entity_type`, `entity_id`, `changed_at DESC`.

### 3.3 Entity-relationship summary (Mermaid)

```mermaid
erDiagram
    AppSettings ||--|| Currency : "cup surcharge currency"
    Currency ||--o{ ExchangeRate : "from"
    Currency ||--o{ ExchangeRate : "to"
    Category ||--o{ Category : "parent"
    Category ||--o{ Product : ""
    Unit ||--o{ Product : ""
    Unit ||--o{ ComboItem : ""
    Unit ||--o{ StockMovement : ""
    Unit ||--o{ PurchaseItem : ""
    Unit ||--o{ OrderItem : ""
    Unit ||--o{ CompetitorPrice : ""
    Product ||--o{ ProductImage : ""
    Product ||--o{ PurchaseItem : ""
    Product ||--o{ PurchasePrice : ""
    Product ||--o{ CompetitorPrice : ""
    Product ||--o{ ProductPrice : ""
    Product ||--o{ ComboItem : ""
    Product ||--|| Stock : ""
    Product ||--o{ StockMovement : ""
    Product ||--o{ OrderItem : ""
    Supplier ||--o{ Purchase : ""
    Store ||--o{ Purchase : ""
    Store ||--o{ PurchasePrice : ""
    Purchase ||--o{ PurchaseItem : ""
    Purchase ||--|| ExchangeRate : "snapshot"
    PurchaseItem }o--|| Product : ""
    PurchaseItem }o--|| Unit : ""
    Competitor ||--o{ CompetitorPrice : ""
    CompetitorPrice }o--|| Competitor : ""
    CompetitorPrice }o--|| Product : ""
    CompetitorPrice }o--|| Unit : ""
    PricingConfiguration ||--|| Product : ""
    ProductPrice }o--|| Product : ""
    Combo ||--o{ ComboItem : ""
    ComboItem }o--|| Combo : ""
    ComboItem }o--|| Product : ""
    ComboItem }o--|| Unit : ""
    Stock ||--o{ StockMovement : ""
    StockMovement }o--|| Product : ""
    Customer ||--o{ Order : ""
    Order ||--o{ OrderItem : ""
    Order ||--o{ Payment : ""
    Order ||--o{ Delivery : ""
    OrderItem }o--|| Order : ""
    OrderItem }o--|| Product : ""
    OrderItem }o--|| Combo : ""
    OrderItem }o--|| Unit : ""
    Payment ||--o{ PaymentAllocation : ""
    PaymentAllocation }o--|| Payment : ""
    PaymentAllocation }o--|| Order : ""
    Order }o--|| PaymentAllocation : ""
    DeliveryZone ||--o{ Delivery : ""
    Delivery }o--|| Order : ""
    Delivery }o--|| DeliveryZone : ""
    CashRegister ||--o{ CashMovement : ""
    CashMovement }o--|| CashRegister : ""
    Currency ||--o{ CashRegister : ""
    Currency ||--o{ ExchangeRate : "target"
    Currency ||--o{ Purchases : ""
    Currency ||--o{ Orders : ""
    Currency ||--o{ Payments : ""
    Currency ||--o{ Expenses : ""
    Currency ||--o{ CompetitorPrices : ""
    Currency ||--o{ ProductPrices : ""
    Currency ||--o{ DeliveryZones : ""
    Currency ||--o{ CashMovements : ""
```

### 3.4 Constraints and indexes summary

- **UUID PKs:** every table has `id TEXT PRIMARY KEY` (UUID v4, generated in Dart).
- **FK integrity:** all relationship columns declare `REFERENCES <table>(id)`; child lines use `ON DELETE CASCADE`; optional references use `ON DELETE SET NULL`.
- **NOT NULL:** all business-required columns are NOT NULL; only genuinely optional data is nullable.
- **CHECK constraints:** profit percentages in [0, 100]; quantities > 0 for line items; `stock_movements.type` in the six allowed values; `orders.status` and `deliveries.status` in allowed sets; `cash_registers.status` in {open, closed}.
- **UNIQUE:** `currencies.code`, `units.symbol`, `pricing_configurations.product_id`, `stock.product_id`; partial unique on `exchange_rates.is_current = 1` per (from, to) pair.
- **Indexes:** all FK columns; date columns for ordering (`_at`, `_date DESC`); lookup columns (`name`, `code`, `symbol`, `status`, `type`, `category`).
- **Timestamps:** `created_at` on every table; `updated_at` on mutable entities.

---

## 4. Drift layer design

### 4.1 Layout (`lib/core/database/`)

```
lib/core/database/
├── app_database.dart        # AppDatabase (singleton, schemaVersion, migrations)
├── database_provider.dart   # Riverpod provider / lifetime management (planned)
├── tables/
│   ├── app_settings_table.dart
│   ├── currency_table.dart
│   ├── exchange_rate_table.dart
│   ├── category_table.dart
│   ├── unit_table.dart
│   ├── product_table.dart
│   ├── product_image_table.dart
│   ├── supplier_table.dart
│   ├── store_table.dart
│   ├── purchase_table.dart
│   ├── purchase_item_table.dart
│   ├── purchase_price_table.dart
│   ├── competitor_table.dart
│   ├── competitor_price_table.dart
│   ├── pricing_configuration_table.dart
│   ├── product_price_table.dart
│   ├── combo_table.dart
│   ├── combo_item_table.dart
│   ├── stock_table.dart
│   ├── stock_movement_table.dart
│   ├── customer_table.dart
│   ├── order_table.dart
│   ├── order_item_table.dart
│   ├── payment_table.dart
│   ├── payment_allocation_table.dart
│   ├── delivery_zone_table.dart
│   ├── delivery_table.dart
│   ├── expense_table.dart
│   ├── cash_register_table.dart
│   ├── cash_movement_table.dart
│   └── audit_log_table.dart
├── daos/
│   ├── settings_dao.dart
│   ├── currency_dao.dart
│   ├── exchange_rate_dao.dart
│   ├── catalog_dao.dart         # category, unit, product, product_image
│   ├── purchase_dao.dart        # purchase, purchase_item, purchase_price
│   ├── competitor_dao.dart
│   ├── pricing_dao.dart         # pricing_configuration, product_price
│   ├── combo_dao.dart           # combo, combo_item
│   ├── inventory_dao.dart       # stock, stock_movement
│   ├── customer_dao.dart        # customer, order, order_item
│   ├── payment_dao.dart         # payment, payment_allocation
│   ├── delivery_dao.dart        # delivery_zone, delivery
│   └── finance_dao.dart         # expense, cash_register, cash_movement, audit_log
└── converters/
    ├── decimal_converter.dart   # TypeConverter<Decimal, String> (TEXT)
    ├── date_time_converter.dart # Documented: Drift native DateTime (INTEGER ms)
    ├── json_converter.dart      # TypeConverter<Map/dynamic, String> (TEXT)
    └── uuid_converter.dart      # TypeConverter<String, String> (identity, documented)
```

### 4.2 AppDatabase

- Single class `AppDatabase` extends `DriftDatabase`.
- Constructor takes a `QueryExecutor` (generated from the database path in the private directory).
- `schemaVersion` starts at **1**; incremented only via non-destructive migrations.
- `migrationStrategy`: `onCreate`, `onUpgrade` (versioned steps), `onDowngrade` (log + recreate-safe path or throw; downgrade not supported for production).
- All tables declared via `DriftDatabase.tables` or accessed through DAOs.
- DAOs are accessed through `AppDatabase` getters or injected as singleton instances.
- `PRAGMA foreign_keys = ON` and `PRAGMA journal_mode = WAL` configured on open.

### 4.3 Tables

Each Drift `Table` subclass declares columns matching section 3.2. Decimal columns use `@TypeConverter()` or column type `TEXT` with the `DecimalConverter`. Money is modeled as two columns (`_amount` TEXT + `_currency_id` TEXT FK) per table row; there is no single `Money` column.

### 4.4 DAOs

One DAO per aggregate (section 4.1). Each DAO:

- Annotated `@DriftAccessor(tables: [...])`.
- Exposes typed queries returning Drift data classes (`$TableInfo` data classes) — these serve as DTOs.
- Insert/update/delete methods return generated IDs or `void`.
- Transactional methods are **not** declared in DAOs; transactions are orchestrated by repository implementations in Data (section 8) calling multiple DAOs inside `appDatabase.transaction(...)`.

DAOs are never imported by Presentation or Domain.

### 4.5 DTOs and mappers

- **DTOs:** the auto-generated Drift data classes (e.g., `$ProductTableInfo`) are the persistence DTOs. No separate hand-written DTOs are required unless a projection is needed.
- **Mappers:** live in `features/<feature>/data/mappers/`. Convert between domain entities/value objects (`docs/domain_model.md` §4) and Drift DTOs:
  - `domain entity → Drift DTO` (for insert/update): expand `Money` into `_amount` + `_currency_id`, serialize `Decimal` to text, convert `DateTime` to ms.
  - `Drift DTO → domain entity` (for read): parse `Decimal` from text, recombine `_amount` + `_currency_id` into `Money`, resolve currency via FK join in Dart.
- Mapper files depend on Domain entities and Core types only; never on Drift table classes imported into Domain.

### 4.6 Type converters

**`DecimalConverter` (`TypeConverter<Decimal, String>`)**

- SQLite column type: `TEXT`.
- `toSql(Decimal d)` → `d.toString()` (canonical, no exponent, full precision).
- `fromSql(String s)` → `Decimal.parse(s)`.
- Never stores `double`. Never uses `double.parse` for money/quantity/rate.
- SQL restriction documented: no `SUM`/`AVG`/`ORDER BY` on Decimal text columns; compute in Dart.

**`DateTime`**: Drift native `DateTime` column type (stored as INTEGER ms since epoch, UTC). No custom converter needed; document usage.

**`JsonConverter` (`TypeConverter<Map<String, dynamic>?, String>`)**: for `rounding_policy` and `audit_logs.previous_values`/`new_values`. Column type TEXT.

**UUID**: stored as plain TEXT; generated with `const Uuid().v4()` in Dart (or Drift's generated UUID support). Documented as identity converter.

---

## 5. Decimal strategy

### 5.1 Rule

**Never use `double` for money, exchange rates, quantities, or financial calculations.** (`PROMPT_MAESTRO.MD` §6.1; `docs/domain_model.md` §6.1; `docs/target_architecture.md` §9 checklist.)

Use the `decimal` package (`Decimal`) for all monetary and quantity values. Rounding only where a business rule requires it or at presentation. No implicit conversion to binary floating point.

### 5.2 Storage representation

| Value | SQLite column type | Dart type | Notes |
|---|---|---|---|
| Money amount | TEXT | `Decimal` (via `DecimalConverter`) | Canonical string, full precision |
| Money currency | TEXT FK | `String` UUID → `Currency` | Resolved by mapper join |
| Quantity | TEXT | `Decimal` | Signed for stock movements |
| Exchange rate | TEXT | `Decimal` | Full history preserved |
| Profit/margin/markup % | TEXT | `Decimal` | Stored as percentage value |
| Conversion factors | TEXT | `Decimal` | Unit family base factor |

Money is stored as a **composite pair** (`_amount` TEXT + `_currency_id` TEXT FK) rather than a single serialized column, so the currency foreign key is enforced by SQLite and the amount remains queryable as text (for display filtering only, never aggregated in SQL).

### 5.3 Computation

All arithmetic (addition, subtraction, multiplication, division, percentage, rounding) is performed in Dart with `Decimal`:

- Money + Money (same currency) → Money
- Money × Decimal (quantity × unit cost) → Money
- Currency conversion → `Decimal` rate × amount, result in target currency `Money`
- Profit = salePrice − cost; Margin = profit / salePrice; Markup = profit / cost (distinct, tested separately)
- CUP price rule: `priceUSD × (usdToCupRate + cupSurcharge)` (surcharge added to the rate, not to the result)

Results keep full precision; rounding applied only where a business rule requires it or at presentation.

### 5.4 SQL restrictions on Decimal text

- No `SUM`, `AVG`, `MIN`, `MAX` on Decimal text columns in SQL.
- No `ORDER BY` on Decimal text columns as if numeric.
- No `WHERE amount > '100'` style numeric comparison on Decimal text.
- Aggregations, ordering, and comparisons involving money are done in Dart after fetching, or via a scaled-integer reporting column if ever required (not adopted here).

### 5.5 Scaled-integer alternative (considered, not adopted)

Storing money as `INTEGER` cents/milli-units was considered and rejected because currency scale varies (CUP/USD/EUR 2 decimals, USDT up to 6+) and fixed scale complicates exchange rates and unit conversions. `Decimal` as TEXT preserves arbitrary precision without scale assumptions.

---

## 6. Migration strategy

### 6.1 Versioning

- `schemaVersion` starts at **1** (initial schema = all tables in section 3.2).
- Incremented by **1** for each backward-compatible, non-destructive change.
- Stored in Drift's `schemaVersion` and persisted in the database; read at open to decide which migration steps to run.

### 6.2 Allowed migration operations (non-destructive)

Only additive operations:

- `addTable(table)` — new tables
- `addColumn(table, column)` — new columns with defaults where needed
- `createTableAndMigration(table)` — Drift helper for new tables

Prohibited (never):

- `deleteTable`
- Dropping or recreating existing tables
- Removing columns
- Changing a column's type in place (add a new column, migrate data, then ignore the old one)

### 6.3 Data compatibility

- Existing user data is preserved across every migration; no data loss during updates (`PROMPT_MAESTRO.MD` §5.1).
- Defaults are provided for new NOT NULL columns so existing rows remain valid.
- Historical snapshots (exchange rate on `purchases`, cost snapshot on `purchase_items`/`order_items`, frozen prices on confirmed orders) are never mutated by migrations or rate changes.
- Soft deletes preferred where a logical row must disappear but history must remain (e.g., mark inactive rather than delete `products`, `combos`, `delivery_zones`); hard delete only for true orphaned line items with cascade.

### 6.4 Migration steps

Each upgrade step is versioned, e.g., `onUpgrade` from 1 → 2 → 3 ..., each step independent and idempotent within its version boundary. Steps are documented as they are authored (P01+).

Example structure (to be filled during implementation):

```dart
MigrationStrategy(
  onCreate: Migrator.createAllTables,
  onUpgrade: (Migrator m, int from, int to) async {
    if (from < 2) await m.addAllColumns(...); // v1 → v2
    if (from < 3) await m.createTable(...);   // v2 → v3
  },
)
```

### 6.5 Testing from prior versions

- Migration tests create a database at schema N (old snapshot), apply the migration chain to the current schemaVersion, and verify:
  - All tables/columns exist.
  - Existing rows are preserved (counts and spot-checked values).
  - Constraints (FKs, UNIQUE, CHECK) still hold.
  - New NOT NULL columns received defaults.
- Tests run against a copy of a prior-version database file (fixture) to prove real upgrade paths, not only fresh creation.

---

## 7. Backup strategy

### 7.1 Scope

Two mechanisms (`PROMPT_MAESTRO.MD` §10):

1. **Local backups** — stored inside the device (app private directory, a `backups/` subfolder).
2. **Export to external storage** — user picks a destination via `file_picker`/`share_plus`.

No cloud sync, no backend dependency.

### 7.2 backup.zip structure

```
backup.zip
├── manifest.json
├── database.sqlite
└── images/
    ├── products/
    └── categories/
```

- `database.sqlite` — a consistent copy of the live Drift/SQLite database.
- `images/` — product and category image files referenced by `product_images.path` (and any future category images), copied preserving relative structure.
- `manifest.json` — metadata and integrity information (below).

### 7.3 manifest.json contents

| Field | Type | Description |
|---|---|---|
| backup_id | String (UUID) | Unique identifier of this backup |
| app_version | String | Application version (from `pubspec.yaml` / package info) |
| schema_version | int | Drift `schemaVersion` of the contained database |
| created_at | String | ISO-8601 UTC timestamp |
| source_platform | String | e.g. "android" |
| database_checksum | String | SHA-256 hex digest of `database.sqlite` |
| image_count | int | Number of image files included |
| integrity_version | int | Manifest format version (1) |

### 7.4 WAL-safe copy (consistent snapshot)

**Never copy the SQLite file while WAL operations are pending.** (`PROMPT_MAESTRO.MD` §10.)

Procedure to produce `database.sqlite`:

1. Ensure no write transaction is in progress (single `AppDatabase` instance; application-level lock around backup).
2. Run `PRAGMA wal_checkpoint(TRUNCATE)` through Drift (`customStatement`) to flush the WAL into the main database file and truncate the WAL.
3. With the connection quiescent, copy the `.sqlite` file (and any `-shm`/`-wal` remnants, which should be empty after TRUNCATE) using `dart:io` `File.copy`.
4. Verify the copy opens read-only and passes `PRAGMA integrity_check`.

Alternative if Drift exposes the underlying SQLite handle: use the SQLite online backup API for a hot consistent copy; otherwise the checkpoint-then-copy approach above is used.

### 7.5 Backup creation flow

1. Acquire backup lock (no concurrent writes).
2. Checkpoint WAL.
3. Copy `database.sqlite` to a staging temp file.
4. Collect image files referenced in `product_images` (and categories) into staging `images/`.
5. Compute SHA-256 of the copied database.
6. Write `manifest.json` with checksum, schemaVersion, timestamps.
7. Zip staging into `backup.zip` at the destination (local `backups/` or user-selected external path).
8. Delete staging; release lock.

### 7.6 Restore flow (validate → temporary → replace)

**Restore is safe: validate first, restore in a temporary location, then replace active data. On failure, the previous state is preserved.** (`PROMPT_MAESTRO.MD` §10.)

1. User selects a `backup.zip` (local or external via `file_picker`).
2. **Validate the zip:** opens, contains `manifest.json` and `database.sqlite`.
3. **Validate the manifest:** parse fields; check `app_version` compatibility; check `schema_version` is migratable to current (equal, or one step behind/ahead with migration path); verify `database_checksum` matches the actual SHA-256 of `database.sqlite` inside the zip.
4. **Extract to a temporary directory** (not the live database location).
5. **Validate the database:** open the temp `database.sqlite` read-only, run `PRAGMA integrity_check`, confirm expected tables exist.
6. **Close the active `AppDatabase`** (drain pending operations, close connections).
7. **Replace:** atomically swap the live database file with the validated temp file (delete live, rename temp, or copy-over with rollback copy of the original kept until success).
8. **Reopen `AppDatabase`** against the restored file; run migration if schemaVersion differs.
9. On **any failure** at any step: discard the temp, keep the original live database untouched, surface a user-understandable error (no technical exception leakage).
10. After successful restore, re-point image paths if they were relative and still valid; log the restore in `audit_logs`.

### 7.7 Recovery and warnings

- Keep a pre-restore copy of the active database before replacing (automatic rollback artifact retained briefly).
- Verify restored database by opening and reading a known table before declaring success.
- Warn the user when no recent external backup exists (`PROMPT_MAESTRO.MD` §10: "Advertir al usuario cuando no exista una copia externa reciente").
- Backup integrity is re-checkable on demand (recompute checksum vs manifest).

---

## 8. Relationship to Domain layer

### 8.1 Ownership of contracts

- **Repository contracts live in Domain** (`features/<feature>/domain/repositories/`), as pure Dart interfaces (see `docs/domain_model.md` §7).
- **Repository implementations live in Data** (`features/<feature>/data/repositories/`), using Drift DAOs from `lib/core/database/`.
- Domain does **not** import Drift, SQLite, Flutter, or Riverpod (`docs/domain_model.md` §2.2).
- Data depends on Domain contracts and Core/database; Data never depends on Presentation or other features' Data.

### 8.2 Data flow

```
Presentation (page/provider)
    → Domain use case (features/*/domain/usecases/)
        → Domain repository contract
            → Data repository implementation (features/*/data/repositories/)
                → Drift DAO (lib/core/database/daos/)
                    → Drift table / SQLite
```

Presentation never accesses DAOs, tables, DTOs, or SQL directly. It calls use cases or repository contracts.

### 8.3 Transactional boundaries

Operations affecting multiple aggregates are executed in a **single Drift transaction** by the Data repository implementation:

- `recordPurchase` / `confirmPurchase`: purchase + purchase items + cost snapshots + exchange rate snapshot + stock entry movements — one transaction (`appDatabase.transaction(...)`). On any failure, the whole transaction reverts.
- `confirmOrder`: order + order items + price freeze + cost snapshot + stock reservation — one transaction.
- `recordMovement` (inventory): updates materialized `Stock` and inserts `StockMovement` atomically.

The Domain contract declares the transactional intent (method name/signature); the mechanism (Drift transaction) is hidden in Data.

### 8.4 Cross-module communication

Features communicate only through Domain contracts/use cases — never by importing another feature's DAO or writing another feature's table directly (`docs/domain_model.md` §8, `docs/target_architecture.md` §6).

Example: `purchases` confirms a purchase and needs inventory updated:

```
purchases/data (PurchaseRepositoryImpl)
    → inventory/domain contract (StockRepository.recordMovement)
        → inventory/data (StockRepositoryImpl + InventoryDao)
```

`purchases` does not import `inventory` DAOs or the `stock_movements` table.

---

## 9. Acceptance criteria coverage (P00-T04)

| # | Criterion | Where addressed |
|---|---|---|
| 1 | Document persistence schema, tables, relationships, foreign keys, constraints, indexes | Section 3 (3.1–3.4) |
| 2 | Define Drift as SQLite access layer; local database is the source of truth | Sections 2.1–2.3, 4 |
| 3 | Define versioned migration strategy and existing data compatibility | Section 6 |
| 4 | Define decimal treatment for amounts and quantities, avoiding double-based monetary calculations | Section 5 |
| 5 | Document local and external backup strategy | Section 7 |

---

## 10. Risks and open decisions

| Risk / decision | Status | Mitigation |
|---|---|---|
| Drift, `decimal`, `path_provider`, `archive`, `file_picker` not yet in `pubspec.yaml` | Not installed | Add dependencies and run `flutter pub get` before implementation; commit `pubspec.yaml` + `pubspec.lock` together |
| `Either<Failure, T>` definition location not fixed | Open (domain_model.md open decision) | Place in `core/errors/`; document in P00-T06/T07 |
| Concrete table/DAO/file names within `lib/core/database/` | Proposed here | Confirm during implementation; this document is the reference |
| Downgrade migrations not supported | By design | `onDowngrade` logs and throws; production only upgrades |
| Decimal text cannot be aggregated in SQL | Documented rule | All money math in Dart; reporting queries fetch rows and compute in Dart |
| Image paths must remain valid after backup/restore | Partial | Store relative paths; verify/re-point on restore; cover in P00-T07 tests |
| Single AppDatabase lifetime and backup locking | To implement | Application-level lock around backup; close DB before replace |

---

## 11. Next steps

1. Add Drift + related dependencies to `pubspec.yaml`; run `flutter pub get`; commit `pubspec.yaml` + `pubspec.lock`.
2. Create `test/` folder (required for `flutter test`).
3. Implement `lib/core/database/` per this document (AppDatabase, tables, converters, DAOs).
4. Implement repository implementations in Data for the first features (settings, currencies, products) using Domain contracts from P00-T03.
5. Write migration tests from schema v1 and repository tests.
6. Proceed to P01 once P00-T04 is reviewed and approved (P00-T08 gate).

---

**Related documents:** `docs/domain_model.md`, `docs/target_architecture.md`, `docs/architecture.md`, `PROMPT_MAESTRO.MD`.
