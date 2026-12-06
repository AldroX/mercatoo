import 'package:mercatto/features/products/data/dtos/currency_dto.dart';
import 'package:mercatto/features/products/domain/entities/exchange_rate.dart';

abstract class ExchangeRateLocalDatasourceInterface {
  Future<List<CurrencyDto>> getCurrencies();
  Future<CurrencyDto?> getBaseCurrency();
  Future<void> insertCurrency(CurrencyDto currency);
  Future<void> setBaseCurrency(String id);
  Future<List<ExchangeRate>> getRateHistory(
    String fromCurrencyId,
    String toCurrencyId,
  );
  Future<ExchangeRate?> getCurrentRate(
    String fromCurrencyId,
    String toCurrencyId,
  );
  Future<void> insertExchangeRate(ExchangeRate rate);
  Future<void> setCurrentRate(String id, bool isCurrent);
}
