/// Implementación del repositorio de ExchangeRate.

import 'package:mercatto/features/exchange_rates/data/datasources/exchange_rate_local_datasource.dart';
import 'package:mercatto/features/exchange_rates/data/mappers/currency_mapper.dart';
import 'package:mercatto/features/exchange_rates/data/mappers/exchange_rate_mapper.dart';
import 'package:mercatto/features/exchange_rates/domain/entities/currency.dart';
import 'package:mercatto/features/exchange_rates/domain/entities/exchange_rate.dart';
import 'package:mercatto/features/exchange_rates/domain/repositories/exchange_rate_repository.dart';

class ExchangeRateRepositoryImpl implements ExchangeRateRepository {
  final ExchangeRateLocalDatasource _datasource;

  ExchangeRateRepositoryImpl(this._datasource);

  @override
  Future<List<CurrencyDomain>> getCurrencies() async {
    final dtos = await _datasource.getAllCurrencies();
    return dtos.map(CurrencyMapper.toDomain).toList();
  }

  @override
  Future<CurrencyDomain> getBaseCurrency() async {
    final dto = await _datasource.getBaseCurrency();
    if (dto == null) {
      throw Exception('No se encontró moneda base (CUP)');
    }
    return CurrencyMapper.toDomain(dto);
  }

  @override
  Future<List<ExchangeRate>> getRateHistory(
    String fromCurrencyId,
    String toCurrencyId,
  ) async {
    final dtos = await _datasource.getRateHistory(fromCurrencyId, toCurrencyId);
    return dtos.map(ExchangeRateMapper.toDomain).toList();
  }

  @override
  Future<ExchangeRate?> getCurrentRate(
    String fromCurrencyId,
    String toCurrencyId,
  ) async {
    final dto = await _datasource.getCurrentRate(fromCurrencyId, toCurrencyId);
    if (dto == null) return null;
    return ExchangeRateMapper.toDomain(dto);
  }

  @override
  Future<String> recordExchangeRate(ExchangeRate rate) async {
    final dto = ExchangeRateMapper.toDto(rate);
    return await _datasource.insertExchangeRate(dto);
  }
}