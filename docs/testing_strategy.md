# Estrategia de Pruebas y Criterios de Calidad

## 1. Propósito y alcance

Este documento formaliza la tarea **P00-T07**: «Definir la estrategia de pruebas y criterios de calidad». Establece:

- Qué reglas de dominio requieren pruebas unitarias (basado en `docs/domain_model.md` §6).
- Criterios para pruebas de repositorios, persistencia, migraciones e integración.
- Validaciones mínimas de calidad obligatorias por cambio: `flutter analyze` + `flutter test`.
- Cómo verificar que las funcionalidades operan sin conexión (offline-first).

Fuente de verdad: `PROMPT_MAESTRO.MD`, `docs/target_architecture.md`, `docs/domain_model.md`, `docs/data_persistence.md`, `docs/component_architecture.md`.

---

## 2. Pirámide de pruebas para mercatto

```
                    ┌─────────────────────┐
                    │  E2E / Integration  │  ← Pocos, críticos (flujos completos)
                    │  (integration_test) │
           ┌───────────────────────────────┐
           │     Widget / Provider         │  ← Medios, UI crítica + providers
           │     (flutter_test)            │
  ┌─────────────────────────────────────────────┐
  │         Data Integration Tests              │  ← Muchos, persistencia real
  │         (flutter_test + Drift memory)       │
┌───────────────────────────────────────────────────┐
│            Domain Unit Tests (Dart VM)            │  ← Base: rápidos, >90% coverage
│            (test, mocktail, fakes)                │
└───────────────────────────────────────────────────┘
```

**Principio:** Domain = pura lógica, se prueba sin Flutter. Data = persistencia real, se prueba con DB en memoria. Presentation = UI + providers, se prueba con widget tests.

---

## 3. Domain Layer — Unit Tests (Capa base)

### 3.1 Qué reglas de dominio testear (derivado de `domain_model.md` §6)

| Regla de negocio (§6) | Qué testear | Prioridad |
|---|---|---|
| **§6.1 Money precision** | `Money` arithmetic: add, subtract, multiply, divide, compare; nunca `double`; redondeo solo en presentación | **Crítica** |
| **§6.2 Currency/Exchange** | `CurrencyConverter`: rate resolution, history, current rate, CUP surcharge rule (`priceUSD × (rate + surcharge)`) | **Crítica** |
| **§6.3 CUP price rule** | `ProductPricingEngine`: auto price = USD × (USD→CUP + surcharge); manual price inmutable | **Crítica** |
| **§6.4 Products** | Unit conversion solo misma familia; `minProfitPct` override [0,100]; orden newest-first | **Alta** |
| **§6.5 Purchases** | `Purchase` ≠ `PurchasePrice`; rate snapshot inmutable; confirm = transacción (purchase + items + stock + cost snapshot); base cost strategy (cheapest/last/manual) | **Crítica** |
| **§6.6 Pricing recalculation** | Solo auto prices; detect < min profit; before/after diff; manual prices frozen; order prices frozen; replacement cost update | **Crítica** |
| **§6.7 Combos** | Cost rollup from components; 4 currencies; rounding policy; manual/auto toggle; availability vs stock | **Alta** |
| **§6.8 Inventory** | 6 movement types exactos; materialized stock = sum(movements); no direct stock change; low-stock alert; transactional ops | **Crítica** |
| **§6.9 Orders** | Price freeze at confirm (snapshot unitPrice + costSnapshot); confirmed immutable; partial payments; statuses | **Crítica** |
| **§6.10 Deliveries** | Zone cost; statuses; no own order state | **Media** |
| **§6.11 Finances** | Income ≠ profit (real profit = historical cost); cash register per currency; exchange gains/losses; audit log | **Alta** |
| **§6.12 Profitability vs Competitiveness** | Margin = profit/price; Markup = profit/cost; competitor age alerts | **Alta** |

### 3.2 Entities + Value Objects a testear (unit tests puros)

| Tipo | Clases | Tests obligatorios |
|---|---|---|
| **Value Objects** | `Money`, `Quantity`, `Unit`, `Currency`, `ExchangeRate`, `RoundingPolicy`, `MoneyProfit`, `Margin`, `Markup` | Constructores, igualdad, aritmética, conversión, validación, edge cases (cero, negativos, overflow) |
| **Entities** | `Product`, `Category`, `Unit`, `Purchase`, `PurchaseItem`, `PurchasePrice`, `Combo`, `ComboItem`, `Stock`, `StockMovement`, `Order`, `OrderItem`, `Payment`, `PaymentAllocation`, `Customer`, `Delivery`, `DeliveryZone`, `Expense`, `CashRegister`, `CashMovement`, `AppSettings` | Invariantes, factory methods, copyWith, serialización (si aplica) |
| **Aggregates** | Raíces: `AppSettings`, `Currency`/`ExchangeRate`, `Product`/`Category`/`Unit`, `Purchase`, `Competitor`, `PricingConfiguration`, `Combo`, `Stock`, `Customer`/`Order`, `Payment`, `DeliveryZone`, `Expense`/`CashRegister` | Consistencia de bordes, cascada de cambios, invariantes de agregado |

### 3.3 Use Cases a testear (con Fakes)

| Use Case | Feature | Dependencias (fakes) | Escenarios clave |
|---|---|---|---|
| `GetProducts` | products | `ProductRepository` | Filtros (category, query, basic), orden, vacío |
| `CreateProduct` / `UpdateProduct` / `DeleteProduct` | products | `ProductRepository` | Validación, duplicados, cascada imágenes |
| `GetCategories` / `CreateCategory` | products | `CategoryRepository` | Jerarquía parentId |
| `GetUnits` / `CreateUnit` | products | `UnitRepository` | Familias, conversión factor |
| `RecordExchangeRate` / `GetCurrentRate` | exchange_rates | `ExchangeRateRepository` | Pares, isCurrent flag, history |
| `RecordPurchase` / `ConfirmPurchase` | purchases | `PurchaseRepository`, `StockRepository` | **Transacción**: purchase + items + stock entries + cost snapshots + rate snapshot; rollback si falla stock |
| `GetPurchasePrices` / `RecordPurchasePrice` | purchases | `PurchaseRepository` | Purchase vs PurchasePrice distinción |
| `GetCompetitorPrices` / `RecordCompetitorPrice` | competitors | `CompetitorRepository` | Edad maxima alerta |
| `RecalculatePrices` | pricing | `PricingConfigurationRepository`, `ExchangeRateRepository`, `PurchaseRepository` | Solo auto; manual frozen; min profit detection; before/after; order prices frozen |
| `CreateCombo` / `UpdateCombo` / `CheckAvailability` | combos | `ComboRepository`, `ProductRepository`, `StockRepository` | Cost rollup; 4 currencies; availability = all components in stock |
| `RecordMovement` / `GetLowStock` | inventory | `StockRepository` | 6 tipos; materialized = sum(movements); alert threshold |
| `CreateOrder` / `ConfirmOrder` | orders | `OrderRepository`, `StockRepository`, `ProductRepository` | Price freeze + cost snapshot; reserve stock; statuses |
| `RecordPayment` / `AllocatePayment` | payments | `PaymentRepository`, `OrderRepository` | Partial; pending balance |
| `CreateDelivery` / `UpdateDeliveryStatus` | deliveries | `DeliveryRepository`, `OrderRepository` | Zone cost; statuses |
| `RecordExpense` / `RecordCashMovement` | finance | `FinanceRepository`, `CashRegisterRepository` | Per currency; materialized balance; exchange gains |
| `GetProductProfitability` / `GetComboProfitability` | profitability | `ProfitabilityRepository`, `OrderRepository`, `PurchaseRepository` | Real profit = historical cost; projected = replacement cost |
| `GenerateReport` / `ExportReport` | reports | `ReportsRepository` | Templates; export format |
| `UpdateSettings` / `Backup` / `Restore` | settings | `AppSettingsRepository`, `BackupService` | Validaciones; backup integrity |

### 3.4 Business Engine (core/business_engine/) — Unit tests puros

| Módulo | Clases | Tests obligatorios |
|---|---|---|
| `exchange/` | `CurrencyConverter`, `ExchangeRateResolver` | Rate resolution (direct, inverse, via base); missing rate handling; history lookup |
| `costing/` | `PurchaseCostCalculator`, `ReplacementCostCalculator` | Base cost strategies (cheapest, last, manual); currency conversion; snapshot immutability |
| `pricing/` | `ProductPricingEngine`, `ComboPricingEngine`, `ProfitCalculator`, `RoundingEngine` | CUP rule; manual vs auto; min profit detection; rounding modes (half_up, half_even, down, up); 4 currencies combo |
| `competitiveness/` | `CompetitorComparator` | Price comparison; age alerts; currency normalization |
| `profitability/` | `ProductProfitability`, `ComboProfitability` | Real profit (historical cost) vs projected (replacement cost); margin vs markup distinction |

### 3.5 Plantilla de test para Use Case + Fake Repository

```dart
// test/unit/features/purchases/usecases/confirm_purchase_test.dart
import 'package:test/test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mercatto/features/purchases/domain/usecases/confirm_purchase.dart';
import 'package:mercatto/features/purchases/domain/repositories/purchase_repository.dart';
import 'package:mercatto/features/inventory/domain/repositories/stock_repository.dart';
import 'package:mercatto/features/purchases/domain/entities/purchase.dart';
import 'package:mercatto/features/purchases/domain/entities/purchase_item.dart';
import 'package:mercatto/features/inventory/domain/entities/stock_movement.dart';
import 'package:mercatto_core/errors/either.dart';
import 'package:mercatto_core/errors/failure.dart';

class FakePurchaseRepository extends Fake implements PurchaseRepository {
  Purchase? _purchase;
  bool _confirmThrows = false;
  
  void setPurchase(Purchase p) => _purchase = p;
  void setConfirmThrows(bool v) => _confirmThrows = v;
  
  @override
  Future<Purchase> getPurchaseById(String id) async => _purchase!;
  
  @override
  Future<Either<Failure, void>> confirmPurchase(String id) async {
    if (_confirmThrows) return left(const Failure.database('confirm failed'));
    return right(null);
  }
  // ... otros métodos stub
}

class FakeStockRepository extends Fake implements StockRepository {
  final List<StockMovement> _movements = [];
  
  @override
  Future<Either<Failure, void>> recordMovement(StockMovement m) async {
    _movements.add(m);
    return right(null);
  }
  
  List<StockMovement> get movements => _movements;
}

void main() {
  group('ConfirmPurchase', () {
    late ConfirmPurchase useCase;
    late FakePurchaseRepository purchaseRepo;
    late FakeStockRepository stockRepo;
    late Purchase purchase;
    
    setUp(() {
      purchaseRepo = FakePurchaseRepository();
      stockRepo = FakeStockRepository();
      useCase = ConfirmPurchase(purchaseRepo, stockRepo);
      
      purchase = Purchase(
        id: 'p1',
        items: [
          PurchaseItem(productId: 'prod1', quantity: Decimal.parse('10'), unitCost: Money(Decimal.parse('5.00'), Currency.cup())),
        ],
        exchangeRateSnapshot: Decimal.parse('120'),
        // ... otros campos
      );
      purchaseRepo.setPurchase(purchase);
    });
    
    test('should confirm purchase and record stock entries for each item', () async {
      final result = await useCase('p1');
      
      expect(result, isA<Right<Failure, void>>());
      expect(stockRepo.movements, hasLength(1));
      expect(stockRepo.movements.first.type, equals(StockMovementType.entryByPurchase));
      expect(stockRepo.movements.first.quantity, equals(Decimal.parse('10')));
      expect(stockRepo.movements.first.originDocumentId, equals('p1'));
    });
    
    test('should return failure when purchase confirmation fails', () async {
      purchaseRepo.setConfirmThrows(true);
      
      final result = await useCase('p1');
      
      expect(result, isA<Left<Failure, void>>());
      expect(stockRepo.movements, isEmpty); // rollback: no stock movements recorded
    });
    
    test('should return failure when stock recording fails', () async {
      stockRepo.setRecordThrows(true); // añadir a fake
      
      final result = await useCase('p1');
      
      expect(result, isA<Left<Failure, void>>());
      // purchaseRepo.confirmPurchase NO fue llamado (transacción atómica)
    });
  });
}
```

### 3.6 Plantilla de test para Value Object (Money)

```dart
// test/unit/core/money/money_test.dart
import 'package:test/test.dart';
import 'package:mercatto_core/money/money.dart';
import 'package:decimal/decimal.dart';

void main() {
  group('Money', () {
    const cup = Currency(code: 'CUP', symbol: '₱', decimals: 2, isBase: true);
    const usd = Currency(code: 'USD', symbol: '\$', decimals: 2, isBase: false);
    
    test('should create with amount and currency', () {
      final money = Money(Decimal.parse('10.50'), cup);
      expect(money.amount, equals(Decimal.parse('10.50')));
      expect(money.currency, equals(cup));
    });
    
    test('should add two moneys of same currency', () {
      final a = Money(Decimal.parse('10.00'), cup);
      final b = Money(Decimal.parse('5.50'), cup);
      final result = a + b;
      expect(result.amount, equals(Decimal.parse('15.50')));
      expect(result.currency, equals(cup));
    });
    
    test('should throw when adding different currencies', () {
      final a = Money(Decimal.parse('10.00'), cup);
      final b = Money(Decimal.parse('5.00'), usd);
      expect(() => a + b, throwsArgumentError);
    });
    
    test('should multiply by decimal', () {
      final money = Money(Decimal.parse('10.00'), cup);
      final result = money * Decimal.parse('1.5');
      expect(result.amount, equals(Decimal.parse('15.00')));
    });
    
    test('should compare equal amounts', () {
      final a = Money(Decimal.parse('10.00'), cup);
      final b = Money(Decimal.parse('10.00'), cup);
      expect(a == b, isTrue);
      expect(a.compareTo(b), equals(0));
    });
    
    test('should convert with exchange rate', () {
      final usdMoney = Money(Decimal.parse('1.00'), usd);
      final rate = Decimal.parse('120.00'); // 1 USD = 120 CUP
      final cupMoney = usdMoney.convert(rate, cup);
      expect(cupMoney.amount, equals(Decimal.parse('120.00')));
      expect(cupMoney.currency, equals(cup));
    });
    
    test('should apply CUP surcharge rule: priceUSD × (rate + surcharge)', () {
      final usdPrice = Money(Decimal.parse('10.00'), usd);
      final rate = Decimal.parse('120.00');
      final surcharge = Decimal.parse('5.00'); // 5 CUP por USD
      final expectedRate = rate + surcharge; // 125
      final cupPrice = usdPrice.convert(expectedRate, cup);
      expect(cupPrice.amount, equals(Decimal.parse('1250.00'))); // 10 * 125
    });
    
    test('should round with policy', () {
      final money = Money(Decimal.parse('10.555'), cup);
      final rounded = money.round(RoundingPolicy.halfUp(Decimal.parse('0.01')));
      expect(rounded.amount, equals(Decimal.parse('10.56')));
    });
  });
}
```

---

## 4. Data Layer — Integration Tests (con Drift real)

### 4.1 Qué testear en Data

| Categoría | Qué testear | Herramienta |
|---|---|---|
| **DAOs** | CRUD, queries con joins, filtros, paginación, ordenamiento | `flutter_test` + `Drift` memory DB |
| **Converters** | `MoneyConverter`, `DecimalConverter`, `UuidConverter`, `DateTimeConverter` — roundtrip sin pérdida precisión | `flutter_test` |
| **Mappers** | `Dto.toEntity()`, `Entity.toDto()` — roundtrip identity | `flutter_test` |
| **Repository Impl** | Implementa contrato Domain; usa DAO + mappers; transacciones | `flutter_test` + memory DB |
| **Migraciones** | `MigrationV1` → `V2` → `V3`... preserva datos; `schemaVersion` incrementa | `flutter_test` |
| **Database** | `AppDatabase` singleton; tablas creadas; foreign keys; índices | `flutter_test` |

### 4.2 Configuración de DB en memoria para tests

```dart
// test/integration/test_utils/test_database.dart
import 'package:drift/drift.dart';
import 'package:mercatto/core/database/app_database.dart';
import 'package:mercatto/core/database/migrations/schema_version.dart';

AppDatabase createTestDatabase() {
  return AppDatabase(NativeDatabase.memory());
}

Future<void> runMigrationTest({
  required int fromVersion,
  required int toVersion,
  required void Function(AppDatabase) seedData,
  required void Function(AppDatabase) verifyData,
}) async {
  final db = AppDatabase(NativeDatabase.memory());
  
  // Aplicar migraciones hasta fromVersion
  await db.migrateTo(fromVersion);
  
  // Seed data en versión fromVersion
  seedData(db);
  
  // Migrar a toVersion
  await db.migrateTo(toVersion);
  
  // Verificar datos preservados
  verifyData(db);
  
  await db.close();
}
```

### 4.3 Plantilla de test para DAO

```dart
// test/integration/data/daos/product_dao_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:mercatto/core/database/app_database.dart';
import 'package:mercatto/core/database/tables/catalog_tables.dart';
import 'package:mercatto/core/database/test_database.dart';

void main() {
  group('ProductDao', () {
    late AppDatabase db;
    late ProductDao dao;
    
    setUp(() {
      db = createTestDatabase();
      dao = db.productDao;
    });
    
    tearDown(() async => await db.close());
    
    test('should insert and retrieve product', () async {
      final companion = ProductsCompanion.insert(
        id: 'prod1',
        name: 'Test Product',
        categoryId: Value('cat1'),
        unitId: 'unit1',
        isBasic: true,
        stockMin: Decimal.parse('5'),
        minProfitPct: Value(Decimal.parse('25')),
      );
      
      await dao.insertProduct(companion);
      final product = await dao.getProductById('prod1');
      
      expect(product, isNotNull);
      expect(product!.name, equals('Test Product'));
      expect(product.isBasic, isTrue);
      expect(product.stockMin, equals(Decimal.parse('5')));
    });
    
    test('should filter products by category', () async {
      await dao.insertProduct(ProductsCompanion.insert(id: 'p1', name: 'P1', categoryId: Value('cat1'), unitId: 'u1', isBasic: true, stockMin: Decimal.parse('0')));
      await dao.insertProduct(ProductsCompanion.insert(id: 'p2', name: 'P2', categoryId: Value('cat2'), unitId: 'u1', isBasic: true, stockMin: Decimal.parse('0')));
      
      final cat1Products = await dao.getProducts(categoryId: 'cat1');
      expect(cat1Products, hasLength(1));
      expect(cat1Products.first.id, equals('p1'));
    });
    
    test('should order products newest-first', () async {
      final now = DateTime.now();
      await dao.insertProduct(ProductsCompanion.insert(id: 'p1', name: 'P1', categoryId: Value('cat1'), unitId: 'u1', isBasic: true, stockMin: Decimal.parse('0'), createdAt: now.subtract(Duration(days: 2))));
      await dao.insertProduct(ProductsCompanion.insert(id: 'p2', name: 'P2', categoryId: Value('cat1'), unitId: 'u1', isBasic: true, stockMin: Decimal.parse('0'), createdAt: now));
      await dao.insertProduct(ProductsCompanion.insert(id: 'p3', name: 'P3', categoryId: Value('cat1'), unitId: 'u1', isBasic: true, stockMin: Decimal.parse('0'), createdAt: now.subtract(Duration(days: 1))));
      
      final products = await dao.getProducts(categoryId: 'cat1');
      expect(products.map((p) => p.id), equals(['p2', 'p3', 'p1']));
    });
  });
}
```

### 4.4 Plantilla de test para RepositoryImpl

```dart
// test/integration/data/repositories/product_repository_impl_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mercatto/core/database/app_database.dart';
import 'package:mercatto/core/database/test_database.dart';
import 'package:mercatto/features/products/data/repositories/product_repository_impl.dart';
import 'package:mercatto/features/products/domain/entities/product.dart';
import 'package:mercatto_core/errors/either.dart';

void main() {
  group('ProductRepositoryImpl', () {
    late AppDatabase db;
    late ProductRepositoryImpl repo;
    
    setUp(() {
      db = createTestDatabase();
      repo = ProductRepositoryImpl(db);
    });
    
    tearDown(() async => await db.close());
    
    test('should create product and return id', () async {
      final product = Product(
        id: 'prod1',
        name: 'Test Product',
        categoryId: 'cat1',
        unitId: 'unit1',
        isBasic: true,
        stockMin: Decimal.parse('5'),
        minProfitPct: Decimal.parse('25'),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      final result = await repo.createProduct(product);
      
      expect(result.isRight(), isTrue);
      final id = result.getOrElse(() => '');
      expect(id, equals('prod1'));
      
      final fetched = await repo.getProductById('prod1');
      expect(fetched.isRight(), isTrue);
      expect(fetched.getOrElse(() => throw 'not found').name, equals('Test Product'));
    });
    
    test('should return failure when duplicate id', () async {
      final product = Product(
        id: 'prod1',
        name: 'Test Product',
        categoryId: 'cat1',
        unitId: 'unit1',
        isBasic: true,
        stockMin: Decimal.parse('5'),
        minProfitPct: Decimal.parse('25'),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      await repo.createProduct(product);
      final result = await repo.createProduct(product);
      
      expect(result.isLeft(), isTrue);
      expect(result.fold((l) => l.message, (r) => ''), contains('unique constraint'));
    });
  });
}
```

### 4.5 Plantilla de test para Migración

```dart
// test/integration/data/migrations/migration_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mercatto/core/database/app_database.dart';
import 'package:mercatto/core/database/test_database.dart';
import 'package:mercatto/core/database/migrations/schema_version.dart';

void main() {
  group('Database Migrations', () {
    test('migration V1 → V2 should preserve existing products and add unit_id not null', () async {
      await runMigrationTest(
        fromVersion: 1,
        toVersion: 2,
        seedData: (db) async {
          await db.into(db.products).insert(ProductsCompanion.insert(
            id: 'prod1',
            name: 'Old Product',
            categoryId: Value('cat1'),
            unitId: 'unit1', // en V1 era nullable
            isBasic: true,
            stockMin: Decimal.parse('0'),
            createdAt: DateTime.now(),
          ));
        },
        verifyData: (db) async {
          final product = await db.select(db.products).where((p) => p.id.equals('prod1')).getSingleOrNull();
          expect(product, isNotNull);
          expect(product!.unitId, equals('unit1')); // preservado
          // verificar que NOT NULL constraint aplica a nuevos inserts
        },
      );
    });
    
    test('migration V2 → V3 should add exchange_rate_snapshot to purchases', () async {
      await runMigrationTest(
        fromVersion: 2,
        toVersion: 3,
        seedData: (db) async {
          await db.into(db.purchases).insert(PurchasesCompanion.insert(
            id: 'pur1',
            supplierId: Value('sup1'),
            purchaseDate: DateTime.now(),
            exchangeRateId: 'rate1',
            exchangeRateSnapshot: Decimal.parse('120'), // nuevo campo
            subtotal: '1000',
            additionalExpenses: '0',
            total: '1000',
            currencyId: 'cup',
            confirmed: false,
          ));
        },
        verifyData: (db) async {
          final purchase = await db.select(db.purchases).where((p) => p.id.equals('pur1')).getSingleOrNull();
          expect(purchase, isNotNull);
          expect(purchase!.exchangeRateSnapshot, equals(Decimal.parse('120')));
        },
      );
    });
    
    test('schemaVersion should increment after each migration', () async {
      final db = createTestDatabase();
      expect(await db.schemaVersion, equals(1));
      await db.migrateTo(2);
      expect(await db.schemaVersion, equals(2));
      await db.migrateTo(3);
      expect(await db.schemaVersion, equals(3));
      await db.close();
    });
  });
}
```

### 4.6 Test de Converters (Decimal, Money, UUID, DateTime)

```dart
// test/integration/data/converters/converters_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mercatto/core/database/converters/decimal_converter.dart';
import 'package:mercatto/core/database/converters/money_converter.dart';
import 'package:mercatto/core/database/converters/uuid_converter.dart';
import 'package:mercatto_core/money/money.dart';
import 'package:decimal/decimal.dart';

void main() {
  group('DecimalConverter', () {
    const converter = DecimalConverter();
    
    test('should convert Decimal to String and back without precision loss', () {
      const values = [
        '0', '1', '10.5', '0.0001', '123456789.123456789',
        '-5.5', '999999999999.999999999',
      ];
      
      for (final v in values) {
        final decimal = Decimal.parse(v);
        final stored = converter.toSql(decimal);
        final restored = converter.fromSql(stored);
        expect(restored, equals(decimal), reason: 'Failed for $v');
      }
    });
  });
  
  group('MoneyConverter', () {
    const converter = MoneyConverter();
    
    test('should convert Money to JSON string and back', () {
      const cup = Currency(code: 'CUP', symbol: '₱', decimals: 2, isBase: true);
      const usd = Currency(code: 'USD', symbol: '\$', decimals: 2, isBase: false);
      
      final cases = [
        Money(Decimal.parse('10.50'), cup),
        Money(Decimal.parse('0.01'), usd),
        Money(Decimal.parse('999999.99'), cup),
      ];
      
      for (final money in cases) {
        final stored = converter.toSql(money);
        final restored = converter.fromSql(stored);
        expect(restored.amount, equals(money.amount));
        expect(restored.currency.code, equals(money.currency.code));
      }
    });
  });
  
  group('UuidConverter', () {
    const converter = UuidConverter();
    
    test('should validate UUID format', () {
      const valid = '550e8400-e29b-41d4-a716-446655440000';
      expect(converter.fromSql(valid), equals(valid));
      expect(() => converter.fromSql('not-a-uuid'), throwsFormatException);
    });
  });
  
  group('DateTimeConverter', () {
    const converter = DateTimeConverter();
    
    test('should preserve microseconds', () {
      final dt = DateTime(2024, 1, 15, 10, 30, 45, 123, 456);
      final stored = converter.toSql(dt);
      final restored = converter.fromSql(stored);
      expect(restored.microsecondsSinceEpoch, equals(dt.microsecondsSinceEpoch));
    });
  });
}
```

---

## 5. Presentation Layer — Widget + Provider Tests

### 5.1 Qué testear en Presentation

| Tipo | Qué testear | Herramienta |
|---|---|---|
| **Widgets críticos** | `ProductCard`, `MoneyField`, `EmptyState`, `ErrorState`, `LoadingIndicator`, `DataTable`, `ProductForm` | `flutter_test` + `golden_toolkit` |
| **Providers (Riverpod)** | `productsProvider` (load, filter, create, update, delete), `exchangeRatesProvider` (record, invalidate), `cartProvider` (add, remove, total) | `flutter_test` + `riverpod_test` |
| **Pantallas clave** | `ProductsPage`, `ConfirmPurchasePage`, `OrderDetailPage`, `DashboardPage` | `flutter_test` (widget test) |
| **Flujos UI completos** | Crear producto → ver en lista → editar → eliminar | `integration_test` |

### 5.2 Plantilla de test para Provider (Riverpod)

```dart
// test/integration/presentation/providers/products_provider_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mercatto/features/products/presentation/providers/products_providers.dart';
import 'package:mercatto/features/products/domain/usecases/get_products.dart';
import 'package:mercatto/features/products/domain/usecases/create_product.dart';
import 'package:mercatto/features/products/domain/entities/product.dart';
import 'package:mercatto_core/errors/either.dart';
import 'package:mercatto_core/errors/failure.dart';

class FakeGetProducts extends Fake implements GetProducts {
  List<Product> _products = [];
  void setProducts(List<Product> p) => _products = p;
  @override
  Future<Either<Failure, List<Product>>> call({String? categoryId, String? query, bool? isBasic}) async => Right(_products);
}

class FakeCreateProduct extends Fake implements CreateProduct {
  bool _throws = false;
  void setThrows(bool v) => _throws = v;
  @override
  Future<Either<Failure, String>> call(Product product) async => _throws ? Left(const Failure.database('create failed')) : Right(product.id);
}

void main() {
  group('ProductsProvider', () {
    late ProviderContainer container;
    late FakeGetProducts getProducts;
    late FakeCreateProduct createProduct;
    
    setUp(() {
      getProducts = FakeGetProducts();
      createProduct = FakeCreateProduct();
      
      container = ProviderContainer(
        overrides: [
          getProductsProvider.overrideWithValue(getProducts),
          createProductProvider.overrideWithValue(createProduct),
        ],
      );
    });
    
    tearDown(() => container.dispose());
    
    test('should load products on initialization', () async {
      final products = [
        Product(id: 'p1', name: 'Product 1', categoryId: 'c1', unitId: 'u1', isBasic: true, stockMin: Decimal.zero, minProfitPct: Decimal.parse('25'), createdAt: DateTime.now(), updatedAt: DateTime.now()),
      ];
      getProducts.setProducts(products);
      
      await container.read(productsNotifierProvider.future);
      
      final state = container.read(productsNotifierProvider);
      expect(state, isA<AsyncData<List<Product>>>());
      expect(state.value, hasLength(1));
    });
    
    test('should create product and refresh list', () async {
      getProducts.setProducts([]);
      
      await container.read(productsNotifierProvider.future);
      
      final newProduct = Product(id: 'p2', name: 'New Product', categoryId: 'c1', unitId: 'u1', isBasic: true, stockMin: Decimal.zero, minProfitPct: Decimal.parse('25'), createdAt: DateTime.now(), updatedAt: DateTime.now());
      
      // Simular creación exitosa
      await container.read(createProductProvider(newProduct).future);
      
      // Verificar que getProducts se invalida (refresh)
      // En implementación real: ref.invalidate(getProductsProvider)
    });
    
    test('should return error state when create fails', () async {
      createProduct.setThrows(true);
      getProducts.setProducts([]);
      
      await container.read(productsNotifierProvider.future);
      
      final result = await container.read(createProductProvider(Product(
        id: 'p3', name: 'Fail', categoryId: 'c1', unitId: 'u1', isBasic: true, stockMin: Decimal.zero, minProfitPct: Decimal.parse('25'), createdAt: DateTime.now(), updatedAt: DateTime.now(),
      )).future);
      
      expect(result.isLeft(), isTrue);
    });
  });
}
```

### 5.3 Plantilla de test para Widget (MoneyField)

```dart
// test/integration/presentation/widgets/money_field_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:mercatto/shared/components/inputs/money_field.dart';
import 'package:mercatto/shared/formatters/money_formatter.dart';
import 'package:mercatto_core/money/money.dart';
import 'package:decimal/decimal.dart';

void main() {
  group('MoneyField', () {
    testWidgets('should format input as money on change', (tester) async {
      Money? capturedValue;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MoneyField(
              initialValue: Money(Decimal.parse('10.50'), Currency.cup()),
              onChanged: (value) => capturedValue = value,
              currency: Currency.cup(),
            ),
          ),
        ),
      );
      
      // Ingresar "2500" → debe formatear como "25.00"
      await tester.enterText(find.byType(TextField), '2500');
      await tester.pump();
      
      expect(capturedValue, isNotNull);
      expect(capturedValue!.amount, equals(Decimal.parse('25.00')));
    });
    
    testWidgets('should show error for invalid input', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MoneyField(
              initialValue: Money.zero(Currency.cup()),
              onChanged: (_) {},
              currency: Currency.cup(),
              validator: (value) => value != null && value.amount < Decimal.zero ? 'Must be positive' : null,
            ),
          ),
        ),
      );
      
      await tester.enterText(find.byType(TextField), '-10');
      await tester.pump();
      
      expect(find.text('Must be positive'), findsOneWidget);
    });
  });
}
```

---

## 6. Offline-First Verification Tests (Obligatorios)

### 6.1 Qué verificar y cómo

| Verificación | Test | Archivo |
|---|---|---|
| **Cero dependencias de red en Domain/Data** | Static analysis: `flutter analyze` + grep para `http`, `dio`, `firebase`, `supabase` en `lib/features/**/domain/`, `lib/features/**/data/`, `lib/core/` | `test/offline/no_network_deps_test.dart` |
| **DB local = fuente de verdad** | Insert → kill process → restart → read data intact | `test/offline/persistence_survival_test.dart` |
| **Backup/Restore integrity** | `BackupService.export()` → `import()` → datos idénticos (counts, checksums, WAL) | `test/offline/backup_restore_test.dart` |
| **Migración no destructiva** | Seed v1 → migrate vN → verify v1 data readable + new schema works | `test/offline/migration_test.dart` (ver §4.5) |
| **Transaccionalidad** | `ConfirmPurchase` falla en stock → purchase NO confirmado, stock NO movido | `test/offline/transaction_rollback_test.dart` |
| **Operaciones sin conexión** | Todos los use cases pasan sin mock de red; solo DB local | `test/offline/offline_operations_test.dart` |

### 6.2 Test de persistencia tras reinicio

```dart
// test/offline/persistence_survival_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mercatto/core/database/app_database.dart';
import 'package:mercatto/core/database/test_database.dart';
import 'package:mercatto/features/products/data/repositories/product_repository_impl.dart';
import 'package:mercatto/features/products/domain/entities/product.dart';
import 'package:decimal/decimal.dart';

void main() {
  group('Persistence Survival (Offline-First)', () {
    test('data survives app restart simulation', () async {
      // === SESIÓN 1 ===
      final db1 = createTestDatabase();
      final repo1 = ProductRepositoryImpl(db1);
      
      final product = Product(
        id: 'survive1',
        name: 'Survivor Product',
        categoryId: 'cat1',
        unitId: 'unit1',
        isBasic: true,
        stockMin: Decimal.parse('10'),
        minProfitPct: Decimal.parse('25'),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      await repo1.createProduct(product);
      await db1.close(); // Simula kill process
      
      // === SESIÓN 2 (nueva instancia, mismo archivo DB en memoria no aplica) ===
      // Para memory DB esto no funciona; en integración real usar file DB temporal
      // Aquí verificamos que el repository impl no asume estado en memoria
      final db2 = createTestDatabase(); // En test real: misma ruta archivo
      final repo2 = ProductRepositoryImpl(db2);
      
      // En memory DB esto falla (nueva instancia); documentar que test real usa file
      // Este test es plantilla para test de integración con archivo real
    });
  });
}
```

> **Nota:** Para tests reales de persistencia, usar `NativeDatabase(DatabaseFile('test_db.sqlite'))` en directorio temporal, no `memory()`.

### 6.3 Test de Backup/Restore

```dart
// test/offline/backup_restore_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mercatto/core/backup/backup_service.dart';
import 'package:mercatto/core/database/app_database.dart';
import 'package:mercatto/core/database/test_database.dart';
import 'package:mercatto/features/products/data/repositories/product_repository_impl.dart';
import 'package:mercatto/features/products/domain/entities/product.dart';
import 'package:decimal/decimal.dart';
import 'dart:io';

void main() {
  group('Backup/Restore', () {
    late Directory tempDir;
    late String dbPath;
    late String backupPath;
    
    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('mercatto_test_');
      dbPath = '${tempDir.path}/app.db';
      backupPath = '${tempDir.path}/backup.zip';
    });
    
    tearDown(() async {
      await tempDir.delete(recursive: true);
    });
    
    test('should export and import backup with data integrity', () async {
      // Crear DB con datos
      final db1 = AppDatabase(NativeDatabase(File(dbPath)));
      final repo1 = ProductRepositoryImpl(db1);
      
      final products = List.generate(10, (i) => Product(
        id: 'prod$i',
        name: 'Product $i',
        categoryId: 'cat1',
        unitId: 'unit1',
        isBasic: true,
        stockMin: Decimal.parse('5'),
        minProfitPct: Decimal.parse('25'),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));
      
      for (final p in products) {
        await repo1.createProduct(p);
      }
      
      // Exportar backup
      final backupService = BackupService(db1);
      await backupService.exportBackup(backupPath);
      await db1.close();
      
      // Verificar backup existe
      expect(File(backupPath).existsSync(), isTrue);
      
      // Importar en nueva DB
      final db2 = AppDatabase(NativeDatabase(File('${tempDir.path}/restored.db')));
      final backupService2 = BackupService(db2);
      await backupService2.importBackup(backupPath);
      
      // Verificar datos restaurados
      final repo2 = ProductRepositoryImpl(db2);
      final restored = await repo2.getProducts();
      
      expect(restored.isRight(), isTrue);
      expect(restored.getOrElse(() => []), hasLength(10));
      
      for (final p in products) {
        final found = restored.getOrElse(() => []).firstWhere((rp) => rp.id == p.id, orElse: () => throw 'not found');
        expect(found.name, equals(p.name));
        expect(found.stockMin, equals(p.stockMin));
      }
      
      await db2.close();
    });
  });
}
```

---

## 7. Quality Gates — Validaciones mínimas por cambio

### 7.1 Pipeline CI obligatorio

```yaml
# .github/workflows/quality.yml
name: Quality Gates

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main]

jobs:
  analyze:
    name: Flutter Analyze
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.24.x'
      - run: flutter pub get
      - run: flutter analyze --fatal-infos
        # Exit code != 0 si hay warnings/infos → fail
  
  test:
    name: Flutter Test + Coverage
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.24.x'
      - run: flutter pub get
      - run: flutter test --coverage --machine > test_results.json
      - name: Check coverage thresholds
        run: |
          # Domain ≥90%, Data ≥80%, Overall ≥75%
          lcov --remove coverage/lcov.info \
            'lib/features/*/presentation/**' \
            'lib/app/**' \
            'lib/shared/**' \
            '*.g.dart' '*.freezed.dart' \
            -o coverage/domain_data.lcov
          
          # Calcular porcentajes (requiere script)
          # Ver docs/testing_strategy.md §7.3
  
  format:
    name: Dart Format
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: dart format --output=none --set-exit-if-changed .
```

### 7.2 Umbrales de cobertura

| Capa | Umbral mínimo | Medición |
|---|---|---|
| **Domain** (core + features/*/domain) | **≥90%** | `lcov` filtrando solo domain |
| **Data** (features/*/data + core/database) | **≥80%** | `lcov` filtrando solo data |
| **Presentation** (features/*/presentation + shared + app) | **≥60%** | `lcov` filtrando solo presentation |
| **Global** | **≥75%** | `lcov` total filtrado generated |

### 7.3 Script de verificación de cobertura

```bash
#!/bin/bash
# scripts/check_coverage.sh

flutter test --coverage

# Domain coverage
lcov --remove coverage/lcov.info \
  'lib/features/*/presentation/**' \
  'lib/features/*/data/**' \
  'lib/app/**' \
  'lib/shared/**' \
  'lib/core/database/**' \
  'lib/core/backup/**' \
  'lib/core/storage/**' \
  '*.g.dart' '*.freezed.dart' \
  -o coverage/domain.lcov

DOMAIN_PCT=$(lcov --summary coverage/domain.lcov 2>&1 | grep -oP 'lines\.\.\.\s+\K[\d.]+')

# Data coverage
lcov --remove coverage/lcov.info \
  'lib/features/*/presentation/**' \
  'lib/features/*/domain/**' \
  'lib/app/**' \
  'lib/shared/**' \
  '*.g.dart' '*.freezed.dart' \
  -o coverage/data.lcov

DATA_PCT=$(lcov --summary coverage/data.lcov 2>&1 | grep -oP 'lines\.\.\.\s+\K[\d.]+')

# Global
lcov --remove coverage/lcov.info \
  '*.g.dart' '*.freezed.dart' \
  -o coverage/global.lcov

GLOBAL_PCT=$(lcov --summary coverage/global.lcov 2>&1 | grep -oP 'lines\.\.\.\s+\K[\d.]+')

echo "Domain: ${DOMAIN_PCT}% (target ≥90%)"
echo "Data: ${DATA_PCT}% (target ≥80%)"
echo "Global: ${GLOBAL_PCT}% (target ≥75%)"

# Fail si no cumple
(( $(echo "$DOMAIN_PCT >= 90" | bc -l) )) || exit 1
(( $(echo "$DATA_PCT >= 80" | bc -l) )) || exit 1
(( $(echo "$GLOBAL_PCT >= 75" | bc -l) )) || exit 1

echo "✅ All coverage thresholds met"
```

---

## 8. Convenciones de testing

### 8.1 Nombres de archivos y tests

| Tipo | Archivo | Group/Test naming |
|---|---|---|
| Domain unit | `test/unit/<feature|core>/<module>_test.dart` | `group('<ClassName>', () { test('should <expected behavior>', ... }` |
| Data integration | `test/integration/data/<daos|repositories|migrations|converters>_test.dart` | `group('<Dao/RepositoryName>', () { test('should <operation>', ... }` |
| Widget | `test/integration/presentation/widgets/<widget>_test.dart` | `testWidgets('<WidgetName> should <behavior>', ...` |
| Provider | `test/integration/presentation/providers/<feature>_provider_test.dart` | `group('<Feature>Provider', () { test('should <action>', ... }` |
| Offline | `test/offline/<verification>_test.dart` | `group('Offline <Verification>', () { test('should <guarantee>', ... }` |

### 8.2 Fakes vs Mocks

| Situación | Qué usar |
|---|---|
| Repository contracts en Use Case tests | **Fake** (implementación en memoria con estado) — ver §3.5 |
| External services (no hay) | N/A |
| Drift DAOs en Repository tests | **DB real en memoria** — no mockear DAOs |
| Riverpod providers en Widget tests | **ProviderContainer con overrides** — ver §5.2 |

### 8.3 Test data builders

```dart
// test/unit/test_utils/builders/product_builder.dart
import 'package:mercatto/features/products/domain/entities/product.dart';
import 'package:decimal/decimal.dart';

class ProductBuilder {
  String _id = 'test-prod-1';
  String _name = 'Test Product';
  String _categoryId = 'cat1';
  String _unitId = 'unit1';
  bool _isBasic = true;
  Decimal _stockMin = Decimal.parse('5');
  Decimal _minProfitPct = Decimal.parse('25');
  DateTime _createdAt = DateTime.now();
  DateTime _updatedAt = DateTime.now();
  
  ProductBuilder withId(String id) { _id = id; return this; }
  ProductBuilder withName(String name) { _name = name; return this; }
  ProductBuilder withCategoryId(String id) { _categoryId = id; return this; }
  ProductBuilder withUnitId(String id) { _unitId = id; return this; }
  ProductBuilder basic(bool v) { _isBasic = v; return this; }
  ProductBuilder stockMin(Decimal v) { _stockMin = v; return this; }
  ProductBuilder minProfitPct(Decimal v) { _minProfitPct = v; return this; }
  ProductBuilder createdAt(DateTime dt) { _createdAt = dt; return this; }
  ProductBuilder updatedAt(DateTime dt) { _updatedAt = dt; return this; }
  
  Product build() => Product(
    id: _id,
    name: _name,
    categoryId: _categoryId,
    unitId: _unitId,
    isBasic: _isBasic,
    stockMin: _stockMin,
    minProfitPct: _minProfitPct,
    createdAt: _createdAt,
    updatedAt: _updatedAt,
  );
  
  static Product aBasicProduct() => ProductBuilder().build();
  static Product aProductWithMinStock() => ProductBuilder().stockMin(Decimal.parse('100')).build();
}
```

---

## 9. Dependencias de testing (añadir a pubspec.yaml)

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  
  # Unit testing
  mocktail: ^1.0.0
  test: ^1.25.0
  
  # Drift testing
  drift_dev: ^2.18.0
  
  # Integration testing
  integration_test:
    sdk: flutter
  
  # Golden tests (opcional)
  golden_toolkit: ^0.15.0
  
  # Coverage
  coverage: ^1.6.0
  lcov: ^0.2.0
```

---

## 10. Checklist de cumplimiento (normativo para P00-T07)

- [ ] **Domain unit tests** cubren todas las reglas §6 de `domain_model.md` (Money, Exchange, CUP rule, Purchases, Pricing, Combos, Inventory, Orders, Finances, Profitability).
- [ ] **Value Objects** (`Money`, `Quantity`, `Unit`, `Currency`, `ExchangeRate`, `RoundingPolicy`, `Margin`, `Markup`) tienen tests de constructores, igualdad, aritmética, conversión, edge cases.
- [ ] **Entities/Aggregates** tienen tests de invariantes, factory methods, copyWith.
- [ ] **Use Cases** probados con **Fakes** (no mocks) — plantilla §3.5.
- [ ] **Business Engine** (`core/business_engine/`) 100% unit tests puros (Dart VM).
- [ ] **DAOs** probados con DB en memoria — CRUD, queries, filtros, orden.
- [ ] **Converters** (Decimal, Money, UUID, DateTime) roundtrip sin pérdida precisión.
- [ ] **Mappers** DTO ↔ Entity roundtrip identity.
- [ ] **RepositoryImpl** probados contra DB real — implementan contrato Domain.
- [ ] **Migraciones** V1→V2→V3... preservan datos; `schemaVersion` incrementa.
- [ ] **Providers (Riverpod)** probados con `ProviderContainer` + overrides.
- [ ] **Widgets críticos** probados con `flutter_test` + `golden_toolkit` (opcional).
- [ ] **Offline-first verification**: cero deps red, persistencia survival, backup/restore, migración no destructiva, transaccionalidad.
- [ ] **Quality Gates CI**: `flutter analyze --fatal-infos`, `flutter test --coverage`, thresholds (Domain ≥90%, Data ≥80%, Global ≥75%), `dart format`.
- [ ] **Convenciones** de nombres, fakes vs mocks, test data builders respetadas.

---

## 11. Trazabilidad de aceptación (P00-T07)

| Criterio de aceptación | Secciones de este documento |
|---|---|
| Definir qué reglas de dominio requieren pruebas unitarias. | Sección 3.1 (tabla §6), 3.2 (entities/VOs), 3.3 (use cases), 3.4 (business engine) |
| Establecer criterios para pruebas de repositorios, persistencia, migraciones e integración. | Sección 4 (DAOs, converters, mappers, repository impl, migraciones) |
| Definir validaciones mínimas de calidad para cada cambio: flutter analyze y flutter test. | Sección 7 (CI pipeline, umbrales cobertura, script verificación) |
| Documentar cómo verificar que las funcionalidades operan sin conexión. | Sección 6 (tabla verificaciones, plantillas persistencia, backup/restore, transaccionalidad) |

---

## 12. Decisiones abiertas (para P00-T08)

- Tool exacto para enforcement de imports entre features (custom lint vs `dependency_validator`).
- Umbral exacto de coverage para Presentation (60% propuesto, ajustable).
- Golden tests: obligatorios solo para design system components o todos los widgets críticos.
- Mutation testing (opcional, post-MVP).
- Contract testing entre features (Pact-like) para validar contratos Domain en CI.

---

**End of document.**