# Domain Model — mercatto

## 1. Purpose and scope

This document defines the **Domain Model** of `mercatto`, a commercial management Flutter application. It is the technical design artifact for task **P00-T03** ("Modelo de dominio: entidades, agregados, value objects, invariantes, contratos de repositorios y límites entre módulos").

It formalizes:

- The domain layer overview and layering rules.
- Aggregates and entities with attributes and responsibilities.
- Value objects (Money, Quantity, Unit, Currency, etc.).
- Relationships between entities.
- Invariants and business rules per domain area (products, purchases, inventory, orders, deliveries, finances).
- Repository interface contracts (Dart-like signatures, independent of Drift/Flutter).
- Module boundaries and cross-module communication rules.
- An independence statement: no Flutter, Riverpod, or Drift imports in Domain.

Language: English. The source requirements are in Spanish in `PROMPT_MAESTRO.MD`; this document translates them into a technical design without changing business meaning.

The domain layer is **pure Dart**. It contains no framework imports, no persistence imports, and no UI imports. All business rules are verifiable with unit tests that do not start Flutter or open a database.

---

## 2. Domain layer overview

### 2.1 Layering rules

The project follows **Clean Architecture** with strict layer separation. Within each feature, the code is organized as:

```
features/<feature>/
├── domain/
│   ├── entities/
│   ├── value_objects/
│   ├── repositories/      (contracts/interfaces only)
│   └── usecases/
├── data/
│   ├── datasources/
│   ├── dto/
│   ├── mappers/
│   └── repositories/      (implementations)
└── presentation/
```

Cross-cutting infrastructure lives in `lib/core/` and `lib/shared/` per `docs/target_architecture.md`.

| Layer | Responsibility | Depends on | May not depend on |
|-------|---------------|------------|-------------------|
| Presentation | UI, interaction, form validation | Domain, Riverpod, shared widgets, app | Data, Drift, SQLite, DAOs, SQL |
| Domain | Business core, entities, contracts, use cases, rules | Dart pure, Core pure capabilities (money, units, business_engine) | Flutter, Riverpod, Drift, SQLite, presentation, data, app |
| Data | Persistence, DTOs, mappers, DAOs, repository implementations | Domain contracts, Core/database, Drift/SQLite | Presentation, app, other features' data |
| Core | Shared technical capabilities: database, business engine, money, units, backup, storage, errors, logging | Technical dependencies and pure core | Features |
| Shared | Reusable UI components, formatters, validators, extensions | Flutter, Dart pure | Features, domain business rules, data, Drift, DAOs |

Dependency direction always points **toward contracts and stable policies**. The inversion between Domain and Data is resolved through repository contracts owned by Domain.

### 2.2 Independence statement

**The Domain layer does not import Flutter, Riverpod, or Drift.** It does not import `package:flutter/*`, `package:flutter_riverpod/*`, or `package:drift/*`. It depends only on `dart:` core libraries and on pure-Dart capabilities in `lib/core/` (money, units, business engine) that themselves have no framework dependencies.

Consequence: every entity, value object, repository contract, use case, business rule, and domain service can be instantiated and tested in a pure Dart VM test with no Flutter test widgets and no open database.

---

## 3. Aggregates and entities

An **aggregate** is a consistency boundary. All mutations inside an aggregate go through its root; external code holds references only to the root. Entities within an aggregate are manipulated only through the root.

The following minimum entity set is required by `PROMPT_MAESTRO.MD` §7:

- AppSettings, Currency, ExchangeRate, Product, Category, Unit, ProductImage, Supplier, Store, Purchase, PurchaseItem, PurchasePrice, Competitor, CompetitorPrice, ProductPrice, PricingConfiguration, Combo, ComboItem, Stock, StockMovement, Customer, Order, OrderItem, Payment, PaymentAllocation, DeliveryZone, Delivery, Expense, CashRegister, CashMovement, AuditLog.

Below each aggregate root lists its constituent entities, attributes, and responsibilities. All monetary attributes use the `Money` value object (see section 4). All identifiers are UUID strings. All timestamps are `DateTime`.

### 3.1 Settings aggregate

Root: `AppSettings`

| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Singleton settings row |
| cupSurcharge | Decimal | Surcharge added to USD/CUP rate for CUP pricing |
| defaultProductProfitPct | Decimal | Initial minimum product profit: 25% |
| defaultComboProfitPct | Decimal | Initial combo profit: 28% |
| roundingPolicy | RoundingPolicy | Default rounding behavior |
| maxCompetitorPriceAgeDays | int | Maximum age of competitor price references |
| updatedAt | DateTime | Last modification timestamp |

Responsibilities: single source of configurable commercial parameters; validates that profit percentages are in [0, 100]; validates surcharge >= 0.

### 3.2 Currency and exchange aggregate

Roots: `Currency`, `ExchangeRate`

`Currency`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Currency identifier |
| code | String | ISO code: CUP, USD, EUR, USDT |
| name | String | Display name |
| isBase | Boolean | True only for CUP |
| symbol | String | Display symbol |
| decimals | int | Display decimals |
| createdAt | DateTime | Creation timestamp |

`ExchangeRate`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Rate observation identifier |
| fromCurrencyId | String (UUID) FK → Currency | Source currency |
| toCurrencyId | String (UUID) FK → Currency | Target currency |
| rate | Decimal | 1 unit of `from` = `rate` units of `to` |
| recordedAt | DateTime | Observation date/time |
| isCurrent | Boolean | Flag for last recorded rate per pair |

Responsibilities: keep full history of rates; the current rate is the last recorded per pair; base currency is CUP; rates from USD/EUR/USDT to CUP and between any pair are supported.

Invariant: for a given (from, to) pair, at most one row has `isCurrent = true`; `isCurrent` rows represent the last recorded rate.

### 3.3 Catalog aggregate

Roots: `Product`, `Category`, `Unit`, `ProductImage`

`Category`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Category identifier |
| name | String | Category name |
| parentId | String (UUID)? FK → Category | Optional parent for hierarchy |
| createdAt | DateTime | Creation timestamp |

`Unit`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Unit identifier |
| symbol | String | e.g. und, g, kg, lb, ml, l |
| family | String | 'count', 'mass', 'volume' |
| conversionFactorToBase | Decimal | Factor to the family base unit |
| createdAt | DateTime | Creation timestamp |

Responsibilities: supported units are Unidad, Gramo, Kilogramo, Libra, Mililitro, Litro. Conversions are allowed only within the same family (g/kg/lb; ml/l). The conversion service centralizes factors.

`Product`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Product identifier |
| name | String | Product name |
| categoryId | String (UUID)? FK → Category | Optional category |
| unitId | String (UUID) FK → Unit | Sale/stock unit |
| isBasic | Boolean | Basic product flag |
| stockMin | Decimal | Minimum stock alert threshold |
| minProfitPct | Decimal? | Product-specific minimum profit override |
| createdAt | DateTime | Creation timestamp |
| updatedAt | DateTime | Last modification timestamp |

Responsibilities: catalog entry; holds reference cost data; delegates pricing to pricing configuration; products are ordered newest-first; filterable by category, name, and basic condition.

`ProductImage`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Image identifier |
| productId | String (UUID) FK → Product | Owner product |
| path | String | Local file path |
| createdAt | DateTime | Creation timestamp |

### 3.4 Purchase aggregate

Roots: `Purchase`, `PurchaseItem`, `PurchasePrice`

**Important distinction (PROMPT_MAESTRO.MD §7):**
- `Purchase` = a real purchase.
- `PurchaseItem` = products/quantities acquired in a purchase.
- `PurchasePrice` = a price observation at a commerce, which may not be a real purchase.
These must not be mixed.

`Purchase`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Purchase identifier |
| supplierId | String (UUID)? FK → Supplier | Supplier (optional) |
| storeId | String (UUID)? FK → Store | Commerce/store where purchased |
| purchaseDate | DateTime | Date of purchase |
| exchangeRateId | String (UUID) FK → ExchangeRate | Rate snapshot used |
| exchangeRateSnapshot | Decimal | Denormalized rate at purchase time |
| subtotal | Money | Sum of item line amounts |
| additionalExpenses | Money | Extra purchase expenses |
| total | Money | Subtotal + additional expenses |
| currencyId | String (UUID) FK → Currency | Purchase currency |
| confirmed | Boolean | Whether the purchase was confirmed |
| confirmedAt | DateTime? | Confirmation timestamp |
| notes | String? | Free text notes |
| createdAt | DateTime | Creation timestamp |

Responsibilities: records a real purchase; stores the rate snapshot so historical cost is immutable; confirming a purchase triggers stock entry movements and replacement-cost recalculation within one transaction.

`PurchaseItem`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Line identifier |
| purchaseId | String (UUID) FK → Purchase | Owner purchase |
| productId | String (UUID) FK → Product | Product |
| quantity | Decimal | Quantity purchased |
| unitId | String (UUID) FK → Unit | Unit of the quantity |
| unitCost | Money | Cost per unit in purchase currency |
| lineTotal | Money | quantity × unitCost |
| costSnapshot | Money | Historical acquisition cost snapshot |

Responsibilities: links products and quantities to a purchase; stores the historical acquisition cost snapshot so later rate changes do not mutate it.

`PurchasePrice`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Observation identifier |
| productId | String (UUID) FK → Product | Observed product |
| storeId | String (UUID) FK → Store | Commerce where observed |
| price | Money | Observed price |
| currencyId | String (UUID) FK → Currency | Price currency |
| observedAt | DateTime | Observation date |
| isPurchase | Boolean | False: observation only, not a real purchase |

Responsibilities: price observations at a commerce without requiring a real purchase; supports price-history consultation and competitor comparison.

### 3.5 Competitor aggregate

Roots: `Competitor`, `CompetitorPrice`

`Competitor`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Competitor/commerce identifier |
| name | String | Commerce name |
| address | String? | Location |
| notes | String? | Notes |
| createdAt | DateTime | Creation timestamp |

`CompetitorPrice`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Price reference identifier |
| competitorId | String (UUID) FK → Competitor | Commerce |
| productId | String (UUID) FK → Product | Product |
| price | Money | Competitor price |
| currencyId | String (UUID) FK → Currency | Price currency |
| quantity | Decimal | Quantity the price refers to |
| unitId | String (UUID) FK → Unit | Unit of the quantity |
| updatedAt | DateTime | Last reference update |
| createdAt | DateTime | Creation timestamp |

Responsibilities: multiple price references per product; each reference includes price, currency, quantity, unit, place, and update date; alerts when a reference exceeds the maximum age configured in settings.

### 3.6 Pricing aggregate

Roots: `ProductPrice`, `PricingConfiguration`

`PricingConfiguration`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Configuration identifier |
| productId | String (UUID) FK → Product | Owner product |
| profitPct | Decimal | Configured profit for this product |
| isManualPrice | Boolean | Whether price was set manually |
| manualPriceCup | Money? | Manual CUP price override |
| autoPriceCup | Money? | Last auto-computed CUP price |
| roundingPolicy | RoundingPolicy | Rounding for this product |
| updatedAt | DateTime | Last configuration change |

Responsibilities: distinguishes manually set prices (never auto-modified) from automatic prices (recalculated on rate/cost change); stores computed CUP price and profit settings.

`ProductPrice`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Price record identifier |
| productId | String (UUID) FK → Product | Product |
| price | Money | Sale price |
| currencyId | String (UUID) FK → Currency | Price currency |
| validFrom | DateTime | Validity start |
| validTo | DateTime? | Validity end |
| source | String | 'auto' or 'manual' |
| createdAt | DateTime | Creation timestamp |

Responsibilities: price history per currency; current price is the latest valid row; historical prices applied to confirmed orders are snapshotted in OrderItem and never mutated.

### 3.7 Combo aggregate

Roots: `Combo`, `ComboItem`

`Combo`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Combo identifier |
| name | String | Combo name |
| profitPct | Decimal | Combo profit (default 28%) |
| isManualPrice | Boolean | Manual price flag |
| manualPriceCup | Money? | Manual CUP price |
| autoPriceCup | Money? | Last auto-computed CUP price |
| roundingPolicy | RoundingPolicy | Rounding policy |
| active | Boolean | Whether combo is available |
| createdAt | DateTime | Creation timestamp |
| updatedAt | DateTime | Last modification |

Responsibilities: composition of products with quantities; cost breakdown in four currencies; profit and final price computation; availability check against inventory.

`ComboItem`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Line identifier |
| comboId | String (UUID) FK → Combo | Owner combo |
| productId | String (UUID) FK → Product | Component product |
| quantity | Decimal | Quantity in combo |
| unitId | String (UUID) FK → Unit | Unit of the quantity |

Responsibilities: defines combo composition; units must be compatible with the product's unit; cost rolls up from component products.

### 3.8 Inventory aggregate

Roots: `Stock`, `StockMovement`

`Stock`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Stock record identifier |
| productId | String (UUID) FK → Product | Product |
| quantityOnHand | Decimal | Materialized current quantity |
| reservedQuantity | Decimal | Quantity reserved for confirmed orders |
| updatedAt | DateTime | Last movement timestamp |

Responsibilities: materialized balance kept for performance; must always be reconcilable against the movement history; never changed directly without a `StockMovement`.

`StockMovement`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Movement identifier |
| productId | String (UUID) FK → Product | Product/variant |
| quantity | Decimal | Signed quantity (positive = entry, negative = exit) |
| type | String | entry_by_purchase, exit_by_sale, positive_adjustment, negative_adjustment, wastage, return |
| movementDate | DateTime | Movement date |
| reason | String | Reason text |
| originDocumentType | String? | Type of origin document |
| originDocumentId | String (UUID)? | Reference to origin document |
| unitCost | Money? | Unit cost at movement time (for valuation) |
| createdAt | DateTime | Creation timestamp |

Responsibilities: every stock change is recorded as a movement; types are exactly the six defined; origin document reference enables traceability; historical movements are immutable.

### 3.9 Customer and order aggregate

Roots: `Customer`, `Order`, `OrderItem`

`Customer`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Customer identifier |
| name | String | Customer name |
| phone | String? | Contact phone |
| address | String? | Address |
| notes | String? | Notes |
| createdAt | DateTime | Creation timestamp |

`Order`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Order identifier |
| customerId | String (UUID) FK → Customer | Customer |
| orderDate | DateTime | Order date |
| status | String | draft, confirmed, cancelled, delivered |
| subtotal | Money | Sum of item line amounts |
| discount | Money | Order-level discount |
| total | Money | Subtotal − discount |
| currencyId | String (UUID) FK → Currency | Order currency |
| pricesFrozen | Boolean | Whether prices were frozen at confirmation |
| confirmedAt | DateTime? | Confirmation timestamp |
| notes | String? | Notes |
| createdAt | DateTime | Creation timestamp |

Responsibilities: coordinates order lifecycle; prices are frozen at confirmation (snapshot in OrderItem); confirmed order prices are immutable even if rates change; supports partial payments and pending balances.

`OrderItem`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Line identifier |
| orderId | String (UUID) FK → Order | Owner order |
| productId | String (UUID) FK → Product | Product |
| comboId | String (UUID)? FK → Combo | Optional combo |
| quantity | Decimal | Ordered quantity |
| unitId | String (UUID) FK → Unit | Unit |
| unitPrice | Money | Price snapshot applied |
| lineTotal | Money | quantity × unitPrice |
| costSnapshot | Money | Cost used for real profit calculation |

Responsibilities: snapshots the price applied and the cost used for real profit; composition of confirmed orders is immutable; cost snapshot enables real profit calculation using historical costs.

### 3.10 Payment aggregate

Roots: `Payment`, `PaymentAllocation`

`Payment`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Payment identifier |
| orderId | String (UUID)? FK → Order | Related order (optional) |
| paymentDate | DateTime | Payment date |
| amount | Money | Paid amount |
| currencyId | String (UUID) FK → Currency | Payment currency |
| method | String | Payment method |
| notes | String? | Notes |
| createdAt | DateTime | Creation timestamp |

`PaymentAllocation`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Allocation identifier |
| paymentId | String (UUID) FK → Payment | Payment |
| orderId | String (UUID) FK → Order | Order |
| amount | Money | Allocated amount |
| allocatedAt | DateTime | Allocation timestamp |

Responsibilities: records partial payments; allocates payments to orders; tracks pending balances.

### 3.11 Delivery aggregate

Roots: `DeliveryZone`, `Delivery`

`DeliveryZone`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Zone identifier |
| name | String | Zone name |
| shippingCost | Money | Transport cost for the zone |
| currencyId | String (UUID) FK → Currency | Cost currency |
| active | Boolean | Zone active flag |
| createdAt | DateTime | Creation timestamp |

`Delivery`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Delivery identifier |
| orderId | String (UUID) FK → Order | Related order |
| zoneId | String (UUID) FK → DeliveryZone | Delivery zone |
| deliveryDate | DateTime? | Scheduled/actual delivery date |
| status | String | pending, preparing, in_transit, delivered, cancelled |
| shippingCost | Money | Transport cost applied |
| notes | String? | Notes |
| createdAt | DateTime | Creation timestamp |

Responsibilities: associates deliveries to orders and zones; exposes delivery state; does not own order logic.

### 3.12 Finance aggregate

Roots: `Expense`, `CashRegister`, `CashMovement`, `AuditLog`

`Expense`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Expense identifier |
| concept | String | Expense concept |
| amount | Money | Expense amount |
| currencyId | String (UUID) FK → Currency | Expense currency |
| expenseDate | DateTime | Expense date |
| category | String? | Expense category |
| notes | String? | Notes |
| createdAt | DateTime | Creation timestamp |

`CashRegister`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Cash register identifier |
| currencyId | String (UUID) FK → Currency | Register currency |
| openingBalance | Money | Opening balance |
| currentBalance | Money | Materialized current balance |
| openedAt | DateTime | Opening timestamp |
| closedAt | DateTime? | Closing timestamp |
| status | String | open, closed |

Responsibilities: cash management per currency; current balance is materialized and reconcilable against movements.

`CashMovement`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Movement identifier |
| cashRegisterId | String (UUID) FK → CashRegister | Register |
| movementDate | DateTime | Movement date |
| type | String | income, expense, conversion |
| amount | Money | Movement amount |
| currencyId | String (UUID) FK → Currency | Movement currency |
| referenceId | String (UUID)? | Related document reference |
| notes | String? | Notes |
| createdAt | DateTime | Creation timestamp |

`AuditLog`
| Attribute | Type | Responsibility |
|-----------|------|----------------|
| id | String (UUID) | Log identifier |
| entityType | String | Type of audited entity |
| entityId | String (UUID) | Audited entity identifier |
| action | String | create, update, delete |
| previousValues | String? | JSON of previous state |
| newValues | String? | JSON of new state |
| changedAt | DateTime | Change timestamp |
| changedBy | String? | Actor identifier |
| createdAt | DateTime | Creation timestamp |

Responsibilities: auditable financial history; records who changed what and when; supports traceability of snapshots and mutations.

---

## 4. Value objects

Value objects are immutable, equality-by-value, and self-validating.

### 4.1 Money

| Attribute | Type |
|-----------|------|
| amount | Decimal |
| currency | Currency |

Responsibilities: represents a monetary amount with its currency; never `double`; arithmetic returns new `Money` instances; comparison only within the same currency; conversion requires an exchange rate and produces a new `Money` in the target currency; rounding applied only where a business rule requires it or at presentation.

Invariant: amount cannot be NaN or infinite; currency is required.

### 4.2 Quantity

| Attribute | Type |
|-----------|------|
| value | Decimal |
| unit | Unit |

Responsibilities: represents a measured quantity with its unit; conversion within the same family delegates to the unit conversion service; equality considers the converted base value.

Invariant: value >= 0 for stock quantities unless a signed movement quantity is explicitly modeled.

### 4.3 Unit

See entity `Unit` (section 3.3). As a value object it carries `symbol`, `family`, and `conversionFactorToBase`. Conversion allowed only within the same family: mass (g, kg, lb) and volume (ml, l); `unidad` (count) converts only to itself.

### 4.4 Currency

See entity `Currency` (section 3.2). Carries `code`, `symbol`, `decimals`, `isBase`. Base currency is CUP.

### 4.5 ExchangeRate

See entity `ExchangeRate` (section 3.2). As a value object used in calculations: pair (from, to), rate, recordedAt.

### 4.6 RoundingPolicy

| Attribute | Type |
|-----------|------|
| mode | String ('half_up', 'half_even', 'down', 'up') |
| increment | Decimal |

Responsibilities: encapsulates configurable rounding; applied to automatic prices; the real profit after rounding is shown.

### 4.7 MoneyProfit / Margin / Markup

Distinct value objects to avoid confusing margin and markup:

- **Profit (monetary)** = salePrice − cost.
- **Margin (percentage)** = profit / salePrice.
- **Markup (percentage)** = profit / cost.

These are computed by the business engine, not stored as entity attributes unless part of a priced snapshot.

---

## 5. Relationships between entities

Cardinality and ownership summary:

- `AppSettings` is a singleton (1 row).
- `Currency` 1:N `ExchangeRate` (rates reference currencies).
- `ExchangeRate` N:1 `Currency` (from), N:1 `Currency` (to).
- `Category` 1:N `Category` (hierarchy via parentId), 1:N `Product`.
- `Unit` 1:N `Product`, 1:N `ComboItem`, 1:N `StockMovement`, 1:N `PurchaseItem`, 1:N `OrderItem`, 1:N `CompetitorPrice`.
- `Product` 1:N `ProductImage`, 1:N `PurchaseItem`, 1:N `PurchasePrice`, 1:N `CompetitorPrice`, 1:N `ProductPrice`, 1:N `ComboItem`, 1:N `Stock`, 1:N `StockMovement`, 1:N `OrderItem`.
- `Supplier` 1:N `Purchase`.
- `Store` 1:N `Purchase`, 1:N `PurchasePrice`.
- `Purchase` 1:N `PurchaseItem`, 1:1 `ExchangeRate` (snapshot).
- `PurchaseItem` N:1 `Purchase`, N:1 `Product`, N:1 `Unit`.
- `PurchasePrice` N:1 `Product`, N:1 `Store`.
- `Competitor` 1:N `CompetitorPrice`.
- `CompetitorPrice` N:1 `Competitor`, N:1 `Product`, N:1 `Unit`.
- `PricingConfiguration` 1:1 `Product`.
- `ProductPrice` N:1 `Product`.
- `Combo` 1:N `ComboItem`.
- `ComboItem` N:1 `Combo`, N:1 `Product`, N:1 `Unit`.
- `Stock` 1:1 `Product`, 1:N `StockMovement`.
- `StockMovement` N:1 `Product`.
- `Customer` 1:N `Order`.
- `Order` 1:N `OrderItem`, 1:N `Payment`, 1:N `Delivery`.
- `OrderItem` N:1 `Order`, N:1 `Product`, N:1 `Combo`, N:1 `Unit`.
- `Payment` 1:N `PaymentAllocation`, N:1 `Order` (optional).
- `PaymentAllocation` N:1 `Payment`, N:1 `Order`.
- `DeliveryZone` 1:N `Delivery`.
- `Delivery` N:1 `Order`, N:1 `DeliveryZone`.
- `Expense` standalone.
- `CashRegister` 1:N `CashMovement`.
- `CashMovement` N:1 `CashRegister`.
- `AuditLog` standalone (references any entity by type + id).

Key design rules:
- `Purchase` and `PurchasePrice` are separate aggregates; a `PurchaseItem` belongs only to a `Purchase`; a `PurchasePrice` is never converted into a `PurchaseItem`.
- `OrderItem` snapshots `unitPrice` and `costSnapshot` at confirmation; confirmed orders are immutable.
- `Stock` is materialized but reconciled against `StockMovement` history; no direct stock changes without a movement.
- `ExchangeRate` snapshot is stored on `Purchase` so historical purchase cost is immutable.

---

## 6. Invariants and business rules

### 6.1 Money precision (global)

- Never use `double` for money, exchange rates, or financial calculations. Use `Decimal` or fixed-point with controlled precision.
- Rounding only where a business rule requires it or at presentation.
- No implicit conversion to binary floating point.
- If Decimal values are stored as TEXT in SQLite, never aggregate or order in SQL as if numeric; compute in Dart or use a scaled numeric representation.

### 6.2 Currency and exchange

- Supported currencies: CUP (base), USD, EUR, USDT.
- Rates keep full history; current rate = last recorded per pair.
- Base currency for conversions is CUP.
- No rate change mutates historical snapshots (rates used in purchases, acquisition costs, order prices, order composition, profit costs).

### 6.3 CUP price rule

For products/combos priced in USD, the CUP price is:

```
priceCUP = priceUSD × (usdToCupRate + cupSurcharge)
```

where `cupSurcharge` comes from `AppSettings`. The surcharge is added to the rate, not applied to the resulting amount.

### 6.4 Products

- A product has exactly one sale/stock `Unit`.
- Unit conversion allowed only within the same family.
- Products are ordered newest-first; filterable by category, name, and basic condition.
- `minProfitPct` may override the settings default; must be in [0, 100].
- Initial default product profit = 25% (configurable in settings).

### 6.5 Purchases

- `Purchase` = real purchase; `PurchasePrice` = observation only. They are never mixed.
- A purchase stores the exchange rate snapshot (`exchangeRateSnapshot`) so acquisition cost is immutable.
- Confirming a purchase, within one transaction: records the purchase, its items, historical costs, the applied rate, and stock entry movements; on failure, the whole transaction reverts.
- Historical acquisition cost (`PurchaseItem.costSnapshot`) is immutable; rate changes do not mutate it.
- When multiple purchase prices exist for a product, the base cost selection strategy is configurable: cheapest, last registered, or manual.

### 6.6 Pricing and recalculation

When a rate or cost changes:
- Identify affected products and combos.
- Recalculate automatic prices only.
- Detect prices below minimum profit.
- Show before/after differences.
- Keep manual prices unchanged (`isManualPrice` respected).
- Freeze confirmed order prices (no recalculation applies to them).
- Recalculate replacement costs and update projected profitability.
- Show a summary of changes.

CUP price rule applies as in §6.3.

### 6.7 Combos

- Initial combo profit = 28% (configurable in settings).
- Combo cost rolls up from component products using their current cost.
- Combo price computed in four currencies.
- Rounding policy configurable per combo; real profit after rounding is shown.
- Manual combo price can be set and restored to automatic.
- Availability verified against inventory stock.

### 6.8 Inventory

- Movement types exactly: `entry_by_purchase`, `exit_by_sale`, `positive_adjustment`, `negative_adjustment`, `wastage`, `return`.
- Each movement stores: product/variant, quantity, type, date, reason, origin document reference.
- No direct stock changes without recording a `StockMovement`.
- Materialized `Stock.quantityOnHand` must be reconcilable against movement history.
- Operations updating stock and orders are transactional.
- Stock minimum configurable; low-stock alerts.

### 6.9 Orders

- Prices are frozen (snapshot) at confirmation into `OrderItem.unitPrice` and `costSnapshot`.
- Confirmed order prices and composition are immutable; rate changes do not alter them.
- Supports partial payments (`Payment`) and pending balances.
- `PaymentAllocation` links payments to orders.
- Order statuses: draft, confirmed, cancelled, delivered.

### 6.10 Deliveries

- A delivery belongs to one order and one zone.
- Delivery zone defines transport cost.
- Delivery statuses: pending, preparing, in_transit, delivered, cancelled.
- Delivery does not own order state; it references the order.

### 6.11 Finances

- Income ≠ profit; real profit uses historical costs (`OrderItem.costSnapshot`), not current replacement cost.
- Cash register managed per currency; current balance materialized and reconcilable against `CashMovement`.
- Expenses recorded with concept, amount, currency, date.
- Exchange gains/losses identified from currency conversions.
- Financial history auditable via `AuditLog`.

### 6.12 Profitability vs competitiveness

- Margin = profit / sale price; Markup = profit / cost. They are not synonyms; defined and tested separately.
- Competitiveness compares own cost/price against `CompetitorPrice` references.
- Alerts when a competitor reference exceeds `maxCompetitorPriceAgeDays`.

---

## 7. Repository interface contracts

Repository contracts live in `features/<feature>/domain/repositories/`. They are Dart-like signatures independent of Drift and Flutter. They return domain entities/value objects or `Either<Failure, T>` results; they never expose DAOs, DTOs, or SQL.

Common import: `package:mercatto_core/...` for pure core types (`Money`, `Decimal`, `DateTime`, `Either`, `Failure`). No `flutter`, `flutter_riverpod`, or `drift`.

```dart
// features/settings/domain/repositories/app_settings_repository.dart
abstract class AppSettingsRepository {
  Future<AppSettings> getSettings();
  Future<void> updateCupSurcharge(Decimal surcharge);
  Future<void> setDefaultProductProfitPct(Decimal pct);
  Future<void> setDefaultComboProfitPct(Decimal pct);
  Future<void> setMaxCompetitorPriceAgeDays(int days);
  Future<void> setRoundingPolicy(RoundingPolicy policy);
}

// features/catalog/domain/repositories/product_repository.dart
abstract class ProductRepository {
  Future<List<Product>> getProducts({String? categoryId, String? query, bool? isBasic});
  Future<Product> getProductById(String id);
  Future<String> createProduct(Product product);
  Future<void> updateProduct(Product product);
  Future<void> deleteProduct(String id);
  Future<List<ProductImage>> getProductImages(String productId);
}

// features/catalog/domain/repositories/category_repository.dart
abstract class CategoryRepository {
  Future<List<Category>> getCategories({String? parentId});
  Future<Category> getCategoryById(String id);
  Future<String> createCategory(Category category);
  Future<void> updateCategory(Category category);
}

// features/catalog/domain/repositories/unit_repository.dart
abstract class UnitRepository {
  Future<List<Unit>> getUnits({String? family});
  Future<Unit> getUnitById(String id);
  Future<String> createUnit(Unit unit);
}

// features/exchange_rates/domain/repositories/exchange_rate_repository.dart
abstract class ExchangeRateRepository {
  Future<List<Currency>> getCurrencies();
  Future<Currency> getBaseCurrency(); // CUP
  Future<List<ExchangeRate>> getRateHistory(String fromCurrencyId, String toCurrencyId);
  Future<ExchangeRate?> getCurrentRate(String fromCurrencyId, String toCurrencyId);
  Future<String> recordExchangeRate(ExchangeRate rate);
}

// features/purchases/domain/repositories/purchase_repository.dart
abstract class PurchaseRepository {
  Future<Purchase> getPurchaseById(String id);
  Future<List<Purchase>> getPurchases({DateTime? from, DateTime? to, String? supplierId, String? storeId});
  Future<String> recordPurchase(Purchase purchase, List<PurchaseItem> items); // transactional
  Future<void> confirmPurchase(String id); // transactional: stock entries + cost snapshots
  Future<List<PurchaseItem>> getPurchaseItems(String purchaseId);
  Future<List<PurchasePrice>> getPurchasePrices(String productId);
  Future<String> recordPurchasePrice(PurchasePrice price);
}

// features/competitors/domain/repositories/competitor_repository.dart
abstract class CompetitorRepository {
  Future<Competitor> getCompetitorById(String id);
  Future<List<Competitor>> getCompetitors();
  Future<String> createCompetitor(Competitor competitor);
  Future<List<CompetitorPrice>> getCompetitorPrices(String productId);
  Future<String> recordCompetitorPrice(CompetitorPrice price);
}

// features/pricing/domain/repositories/pricing_configuration_repository.dart
abstract class PricingConfigurationRepository {
  Future<PricingConfiguration?> getConfiguration(String productId);
  Future<String> saveConfiguration(PricingConfiguration config);
  Future<List<ProductPrice>> getPriceHistory(String productId);
  Future<String> saveProductPrice(ProductPrice price);
}

// features/combos/domain/repositories/combo_repository.dart
abstract class ComboRepository {
  Future<List<Combo>> getCombos({bool? activeOnly});
  Future<Combo> getComboById(String id);
  Future<List<ComboItem>> getComboItems(String comboId);
  Future<String> createCombo(Combo combo, List<ComboItem> items);
  Future<void> updateCombo(Combo combo);
  Future<void> setComboActive(String id, bool active);
}

// features/inventory/domain/repositories/stock_repository.dart
abstract class StockRepository {
  Future<Stock?> getStock(String productId);
  Future<List<StockMovement>> getMovements(String productId, {DateTime? from, DateTime? to, String? type});
  Future<void> recordMovement(StockMovement movement); // updates materialized stock atomically
  Future<List<Stock>> getLowStock();
}

// features/customers/domain/repositories/customer_repository.dart
abstract class CustomerRepository {
  Future<Customer> getCustomerById(String id);
  Future<List<Customer>> getCustomers({String? query});
  Future<String> createCustomer(Customer customer);
  Future<void> updateCustomer(Customer customer);
}

// features/orders/domain/repositories/order_repository.dart
abstract class OrderRepository {
  Future<Order> getOrderById(String id);
  Future<List<Order>> getOrders({String? customerId, String? status, DateTime? from, DateTime? to});
  Future<String> createOrder(Order order, List<OrderItem> items);
  Future<void> confirmOrder(String id); // freezes prices, snapshots costs
  Future<void> cancelOrder(String id);
  Future<List<OrderItem>> getOrderItems(String orderId);
}

// features/payments/domain/repositories/payment_repository.dart
abstract class PaymentRepository {
  Future<Payment> getPaymentById(String id);
  Future<List<Payment>> getPayments({String? orderId, DateTime? from, DateTime? to});
  Future<String> recordPayment(Payment payment);
  Future<String> allocatePayment(PaymentAllocation allocation);
  Future<Money> getPendingBalance(String orderId);
}

// features/deliveries/domain/repositories/delivery_repository.dart
abstract class DeliveryRepository {
  Future<Delivery> getDeliveryById(String id);
  Future<List<Delivery>> getDeliveries({String? orderId, String? status});
  Future<String> createDelivery(Delivery delivery);
  Future<void> updateDeliveryStatus(String id, String status);
  Future<List<DeliveryZone>> getDeliveryZones({bool? activeOnly});
}

// features/finance/domain/repositories/finance_repository.dart
abstract class FinanceRepository {
  Future<List<Expense>> getExpenses({DateTime? from, DateTime? to, String? category});
  Future<String> recordExpense(Expense expense);
  Future<CashRegister> getCashRegister(String currencyId);
  Future<List<CashMovement>> getCashMovements(String registerId);
  Future<String> recordCashMovement(CashMovement movement);
  Future<List<AuditLog>> getAuditLog({String? entityType, String? entityId, DateTime? from, DateTime? to});
}
```

Transactional boundaries: methods that affect multiple aggregates (e.g. `recordPurchase`, `confirmPurchase`, `confirmOrder`) are implemented in Data within a single Drift transaction; the Domain contract declares the intent but not the mechanism.

---

## 8. Module boundaries and cross-module communication

### 8.1 Allowed communication mechanisms

Features communicate only through:

1. **Domain contracts** — repository interfaces owned by the defining feature, with input/output types in domain or pure core.
2. **Use cases** — application operations with explicit intent, transactional or idempotent when required.
3. **Application services** — coordination of a flow across several modules, without becoming a global service that knows all modules.

### 8.2 Prohibitions

- No importing DAOs of another feature.
- No querying or modifying another feature's tables directly.
- No circular dependencies between features.
- No global services that know every module.
- No accessing another module's repository implementation when a domain contract exists.
- No using a Data repository as a public API between features.

### 8.3 Example: purchases ↔ inventory

Confirming a purchase must update inventory, but `purchases` does not import the inventory DAO or write the `inventory` table.

```
purchases/presentation
  → purchases/domain (ConfirmPurchase use case)
    → inventory/domain (StockRepository contract: recordMovement)
      → inventory/data (StockRepositoryImpl + Drift DAO)
```

Direction: `purchases` consumes a public contract of `inventory`; `inventory` does not know `purchases`. The transactional boundary and exact use-case signature are defined during implementation (P00-T04/P00-T05).

### 8.4 Cross-feature dependency summary

| Consumer | Contract consumed | Example |
|----------|-------------------|---------|
| purchases | inventory/domain | record stock entry on purchase confirmation |
| orders | inventory/domain | reserve stock on order confirmation |
| orders | products/domain | read product cost snapshot for profitability |
| combos | products/domain | roll up component costs |
| combos | inventory/domain | check availability |
| pricing | exchange_rates/domain | resolve current rate for recalculation |
| pricing | purchases/domain | read historical acquisition cost |
| finance | orders/domain | read order cost snapshots for real profit |
| finance | payments/domain | read payments for cash movements |
| deliveries | orders/domain | link delivery to order |
| dashboard | multiple | compose summaries from exposed use cases only |

---

## 9. Business engine concepts

Per `PROMPT_MAESTRO.MD` §6.4, the business engine is conceptually organized (lives in `core/business_engine/`, pure Dart):

- **exchange**: `currency_converter`, `exchange_rate_resolver`
- **costing**: `purchase_cost_calculator`, `replacement_cost_calculator`
- **pricing**: `product_pricing_engine`, `combo_pricing_engine`, `profit_calculator`, `rounding_engine`
- **competitiveness**: `competitor_comparator`
- **profitability**: `product_profitability`, `combo_profitability`

These are invoked from domain use cases. They are testable without Flutter or a database. They implement:

- Replacement cost recalculation on rate change.
- Automatic price recalculation (respecting manual prices).
- Profit/margin/markup computation with distinct definitions.
- CUP price rule: `priceUSD × (usdToCupRate + cupSurcharge)`.
- Unit conversion within families.
- Profitability using historical costs (real profit) vs replacement cost (projected).

---

## 10. Acceptance criteria coverage (P00-T03)

| # | Criterion | Where addressed |
|---|-----------|-----------------|
| 1 | Entities, relationships, value objects, aggregates identified | Sections 3, 4, 5 |
| 2 | Invariants and business rules for products, purchases, inventory, orders, deliveries, finances | Section 6 |
| 3 | Repository interfaces and module boundaries | Sections 7, 8 |
| 4 | Business logic independent of Flutter and storage details | Sections 2.2, 7, 9 |

---

## 11. Open decisions (to be resolved in later P00 tasks)

- Concrete class names and file names within each feature (skeleton only).
- `Either<Failure, T>` definition location (core/errors or shared).
- Decimal package selection and fixed-point representation details (P00-T04).
- Transactional boundary enforcement mechanism (P00-T04/P00-T07).
- AuditLog actor model and PIN/roles scope (P00-T08).

---

**End of document.**
