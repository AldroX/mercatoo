/// Migración V1 del esquema de base de datos.
///
/// Define el esquema inicial de tablas para la base de datos local.
library;

class MigrationV1 {
  /// Versión del esquema.
  static const int schemaVersion = 1;

  /// Sentencias SQL para crear todas las tablas V1.
  static List<String> get createStatements => [
    '''
      CREATE TABLE IF NOT EXISTS app_settings (
        id TEXT PRIMARY KEY,
        cup_surcharge TEXT NOT NULL,
        default_product_profit_pct TEXT NOT NULL,
        default_combo_profit_pct TEXT NOT NULL,
        rounding_policy TEXT NOT NULL,
        max_competitor_price_age_days INTEGER NOT NULL
      )
    ''',
    '''
      CREATE TABLE IF NOT EXISTS currencies (
        id TEXT PRIMARY KEY,
        code TEXT UNIQUE NOT NULL,
        name TEXT NOT NULL,
        symbol TEXT NOT NULL,
        decimals INTEGER NOT NULL,
        is_base INTEGER NOT NULL
      )
    ''',
    '''
      CREATE TABLE IF NOT EXISTS exchange_rates (
        id TEXT PRIMARY KEY,
        from_currency_id TEXT NOT NULL,
        to_currency_id TEXT NOT NULL,
        rate TEXT NOT NULL,
        buy_rate TEXT NOT NULL,
        sell_rate TEXT NOT NULL,
        recorded_at TEXT NOT NULL,
        is_current INTEGER NOT NULL
      )
    ''',
    '''
      CREATE TABLE IF NOT EXISTS categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        parent_id TEXT
      )
    ''',
    '''
      CREATE TABLE IF NOT EXISTS units (
        id TEXT PRIMARY KEY,
        symbol TEXT NOT NULL,
        family TEXT NOT NULL,
        conversion_factor_to_base TEXT NOT NULL
      )
    ''',
    '''
      CREATE TABLE IF NOT EXISTS products (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category_id TEXT,
        unit_id TEXT NOT NULL,
        is_basic INTEGER NOT NULL,
        stock_min TEXT NOT NULL,
        min_profit_pct TEXT
      )
    ''',
    '''
      CREATE TABLE IF NOT EXISTS product_images (
        id TEXT PRIMARY KEY,
        product_id TEXT NOT NULL,
        path TEXT NOT NULL
      )
    ''',
    '''
      CREATE TABLE IF NOT EXISTS audit_log (
        id TEXT PRIMARY KEY,
        entity_type TEXT NOT NULL,
        entity_id TEXT NOT NULL,
        action TEXT NOT NULL,
        previous_values TEXT,
        new_values TEXT,
        changed_at TEXT NOT NULL,
        changed_by TEXT
      )
    ''',
  ];
}