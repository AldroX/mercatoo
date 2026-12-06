library;

/// Implementación en memoria del datasource de tasas de cambio.
import 'package:mercatto/features/products/data/dtos/currency_dto.dart';
import 'package:mercatto/features/products/data/datasources/exchange_rate_local_datasource_interface.dart';
import 'package:mercatto/features/products/domain/entities/exchange_rate.dart';

class ExchangeRateLocalDatasource implements ExchangeRateLocalDatasourceInterface {
  final List<CurrencyDto> _currencies = [];
  final List<ExchangeRate> _exchangeRates = [];

  @override
  Future<List<CurrencyDto>> getCurrencies() async {
    return List.from(_currencies);
  }

  @override
  Future<CurrencyDto?> getBaseCurrency() async {
    final base = _currencies.where((c) => c.isBase);
    return base.isNotEmpty ? base.first : null;
  }

  @override
  Future<void> insertCurrency(CurrencyDto currency) async {
    final existing = _currencies.indexWhere((c) => c.id == currency.id);
    if (existing != -1) {
      _currencies[existing] = currency;
    } else {
      _currencies.add(currency);
    }
  }

  @override
  Future<void> setBaseCurrency(String id) async {
    final idx = _currencies.indexWhere((c) => c.id == id);
    if (idx != -1) {
      _currencies[idx] = _currencies[idx].copyWith(isBase: _currencies[idx].id == id);
    }
  }

  @override
  Future<List<ExchangeRate>> getRateHistory(
    String fromCurrencyId,
    String toCurrencyId,
  ) async {
    return _exchangeRates.where(
      (r) => r.fromCurrencyId == fromCurrencyId && r.toCurrencyId == toCurrencyId,
    ).toList();
  }

  @override
  Future<ExchangeRate?> getCurrentRate(
    String fromCurrencyId,
    String toCurrencyId,
  ) async {
    final rates = _exchangeRates.where(
      (r) => r.fromCurrencyId == fromCurrencyId &&
          r.toCurrencyId == toCurrencyId &&
          r.isCurrent,
    );
    return rates.isNotEmpty ? rates.first : null;
  }

  @override
  Future<void> insertExchangeRate(ExchangeRate rate) async {
    final index = _exchangeRates.indexWhere(
      (r) => r.fromCurrencyId == rate.fromCurrencyId &&
          r.toCurrencyId == rate.toCurrencyId &&
          r.recordedAt == rate.recordedAt,
    );
    if (index != -1) {
      _exchangeRates[index] = rate;
    } else {
      _exchangeRates.add(rate);
    }
  }

  @override
  Future<void> setCurrentRate(String id, bool isCurrent) async {
    final index = _exchangeRates.indexWhere((r) => r.id == id);
    if (index != -1) {
      final old = _exchangeRates[index];
      _exchangeRates[index] = ExchangeRate(
        id: old.id,
        fromCurrencyId: old.fromCurrencyId,
        toCurrencyId: old.toCurrencyId,
        rate: old.rate,
        recordedAt: old.recordedAt,
        isCurrent: isCurrent,
      );
    }
  }
}
