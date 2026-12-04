/// Contrato de repositorio de ExchangeRate.
///
/// Interfaz de dominio independiente de Drift/Flutter.
library;

import '../entities/currency.dart';
import '../entities/exchange_rate.dart';

abstract class ExchangeRateRepository {
  /// Obtiene todas las monedas.
  Future<List<CurrencyDomain>> getCurrencies();

  /// Obtiene la moneda base (CUP).
  Future<CurrencyDomain> getBaseCurrency();

  /// Obtiene el historial de tasas para un par.
  Future<List<ExchangeRate>> getRateHistory(
    String fromCurrencyId,
    String toCurrencyId,
  );

  /// Obtiene la tasa actual para un par.
  Future<ExchangeRate?> getCurrentRate(
    String fromCurrencyId,
    String toCurrencyId,
  );

  /// Registra una nueva tasa de cambio.
  Future<String> recordExchangeRate(ExchangeRate rate);
}