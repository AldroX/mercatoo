/// Tablas de base de datos V1 (esquema inicial).
///
/// Definiciones de tablas como clases Dart puras (sin codegen de Drift
/// por ahora; la integración completa con Drift se completará en P01-T02).
library;

class AppSettingsTable {
  static const String tableName = 'app_settings';
  static const String id = 'id';
  static const String cupSurcharge = 'cup_surcharge';
  static const String defaultProductProfitPct = 'default_product_profit_pct';
  static const String defaultComboProfitPct = 'default_combo_profit_pct';
  static const String roundingPolicy = 'rounding_policy';
  static const String maxCompetitorPriceAgeDays = 'max_competitor_price_age_days';
}

class CurrenciesTable {
  static const String tableName = 'currencies';
  static const String id = 'id';
  static const String code = 'code';
  static const String name = 'name';
  static const String symbol = 'symbol';
  static const String decimals = 'decimals';
  static const String isBase = 'is_base';
}

class ExchangeRatesTable {
  static const String tableName = 'exchange_rates';
  static const String id = 'id';
  static const String fromCurrencyId = 'from_currency_id';
  static const String toCurrencyId = 'to_currency_id';
  static const String rate = 'rate';
  static const String buyRate = 'buy_rate';
  static const String sellRate = 'sell_rate';
  static const String recordedAt = 'recorded_at';
  static const String isCurrent = 'is_current';
}

class CategoriesTable {
  static const String tableName = 'categories';
  static const String id = 'id';
  static const String name = 'name';
  static const String parentId = 'parent_id';
}

class UnitsTable {
  static const String tableName = 'units';
  static const String id = 'id';
  static const String symbol = 'symbol';
  static const String family = 'family';
  static const String conversionFactorToBase = 'conversion_factor_to_base';
}

class ProductsTable {
  static const String tableName = 'products';
  static const String id = 'id';
  static const String name = 'name';
  static const String categoryId = 'category_id';
  static const String unitId = 'unit_id';
  static const String isBasic = 'is_basic';
  static const String stockMin = 'stock_min';
  static const String minProfitPct = 'min_profit_pct';
}

class ProductImagesTable {
  static const String tableName = 'product_images';
  static const String id = 'id';
  static const String productId = 'product_id';
  static const String path = 'path';
}

class AuditLogTable {
  static const String tableName = 'audit_log';
  static const String id = 'id';
  static const String entityType = 'entity_type';
  static const String entityId = 'entity_id';
  static const String action = 'action';
  static const String previousValues = 'previous_values';
  static const String newValues = 'new_values';
  static const String changedAt = 'changed_at';
  static const String changedBy = 'changed_by';
}