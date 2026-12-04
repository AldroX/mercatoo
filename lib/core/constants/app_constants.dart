import 'package:decimal/decimal.dart';

/// Constantes técnicas transversales de la aplicación.
class AppConstants {
  /// Versión de la aplicación.
  static const String appVersion = '0.1.0';

  /// Nombre de la aplicación.
  static const String appName = 'Mercatto';

  /// Moneda base del sistema.
  static const String baseCurrencyCode = 'CUP';

  /// Ganancia mínima por defecto para productos (25%).
  static final Decimal defaultProductProfitPct = Decimal.fromInt(25);

  /// Ganancia mínima por defecto para combos (28%).
  static final Decimal defaultComboProfitPct = Decimal.fromInt(28);

  /// Máxima edad en días para precios de competidor.
  static const int maxCompetitorPriceAgeDays = 30;

  /// Surcharge por defecto para conversión CUP.
  static final Decimal defaultCupSurcharge = Decimal.zero;

  /// Límite de historial de tasas de cambio.
  static const int maxExchangeRateHistoryDays = 365;
}

/// Constantes específicas de la base de datos.
class DatabaseConstants {
  /// Versión actual del esquema.
  static const int schemaVersion = 1;

  /// Nombre del archivo de base de datos.
  static const String databaseFileName = 'mercatto.db';

  /// Nombre de la tabla de configuración.
  static const String tableSettings = 'app_settings';

  /// Nombre de la tabla de auditoría.
  static const String tableAuditLog = 'audit_log';
}

/// Claves de identificación de features.
class FeatureKeys {
  static const exchangeRates = 'exchange_rates';
  static const products = 'products';
  static const purchases = 'purchases';
  static const inventory = 'inventory';
  static const orders = 'orders';
  static const combos = 'combos';
  static const customers = 'customers';
  static const finance = 'finance';
  static const settings = 'settings';
}