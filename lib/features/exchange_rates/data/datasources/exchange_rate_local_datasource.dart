/// Datasource local para operaciones de tasas de cambio.
///
/// Usa consultas SQL directas sobre la base de datos Drift/SQLite.

import 'package:mercatto/core/database/app_database.dart';
import 'package:mercatto/core/database/tables/tables.dart';
import 'package:mercatto/features/exchange_rates/data/dto/currency_dto.dart';
import 'package:mercatto/features/exchange_rates/data/dto/exchange_rate_dto.dart';

class ExchangeRateLocalDatasource {
  final AppDatabase _database;

  ExchangeRateLocalDatasource(this._database);

  // --- Currencies ---

  Future<List<CurrencyDto>> getAllCurrencies() async {
    final results = await _database.executor.runSelect(
      'SELECT * FROM ${CurrenciesTable.tableName} ORDER BY ${CurrenciesTable.code}',
      [],
    );
    return results.map((row) => CurrencyDto.fromMap(row)).toList();
  }

  Future<CurrencyDto?> getBaseCurrency() async {
    final results = await _database.executor.runSelect(
      'SELECT * FROM ${CurrenciesTable.tableName} WHERE ${CurrenciesTable.isBase} = 1 LIMIT 1',
      [],
    );
    if (results.isEmpty) return null;
    return CurrencyDto.fromMap(results.first);
  }

  Future<void> insertCurrency(CurrencyDto currency) async {
    await _database.executor.runInsert(
      '''INSERT INTO ${CurrenciesTable.tableName}
         (${CurrenciesTable.id}, ${CurrenciesTable.code}, ${CurrenciesTable.name},
          ${CurrenciesTable.symbol}, ${CurrenciesTable.decimals}, ${CurrenciesTable.isBase})
         VALUES (?, ?, ?, ?, ?, ?)''',
      [
        currency.id,
        currency.code,
        currency.name,
        currency.symbol,
        currency.decimals,
        currency.isBase ? 1 : 0,
      ],
    );
  }

  Future<void> updateCurrency(CurrencyDto currency) async {
    await _database.executor.runUpdate(
      '''UPDATE ${CurrenciesTable.tableName}
         SET ${CurrenciesTable.code} = ?, ${CurrenciesTable.name} = ?,
             ${CurrenciesTable.symbol} = ?, ${CurrenciesTable.decimals} = ?,
             ${CurrenciesTable.isBase} = ?
         WHERE ${CurrenciesTable.id} = ?''',
      [
        currency.code,
        currency.name,
        currency.symbol,
        currency.decimals,
        currency.isBase ? 1 : 0,
        currency.id,
      ],
    );
  }

  // --- Exchange Rates ---

  Future<List<ExchangeRateDto>> getRateHistory(
    String fromCurrencyId,
    String toCurrencyId,
  ) async {
    final results = await _database.executor.runSelect(
      '''SELECT * FROM ${ExchangeRatesTable.tableName}
         WHERE ${ExchangeRatesTable.fromCurrencyId} = ?
           AND ${ExchangeRatesTable.toCurrencyId} = ?
         ORDER BY ${ExchangeRatesTable.recordedAt} DESC''',
      [fromCurrencyId, toCurrencyId],
    );
    return results.map((row) => ExchangeRateDto.fromMap(row)).toList();
  }

  Future<ExchangeRateDto?> getCurrentRate(
    String fromCurrencyId,
    String toCurrencyId,
  ) async {
    final results = await _database.executor.runSelect(
      '''SELECT * FROM ${ExchangeRatesTable.tableName}
         WHERE ${ExchangeRatesTable.fromCurrencyId} = ?
           AND ${ExchangeRatesTable.toCurrencyId} = ?
           AND ${ExchangeRatesTable.isCurrent} = 1
         LIMIT 1''',
      [fromCurrencyId, toCurrencyId],
    );
    if (results.isEmpty) return null;
    return ExchangeRateDto.fromMap(results.first);
  }

  Future<String> insertExchangeRate(ExchangeRateDto rate) async {
    await _database.executor.runInsert(
      '''INSERT INTO ${ExchangeRatesTable.tableName}
         (${ExchangeRatesTable.id}, ${ExchangeRatesTable.fromCurrencyId},
          ${ExchangeRatesTable.toCurrencyId}, ${ExchangeRatesTable.rate},
          ${ExchangeRatesTable.buyRate}, ${ExchangeRatesTable.sellRate},
          ${ExchangeRatesTable.recordedAt}, ${ExchangeRatesTable.isCurrent})
         VALUES (?, ?, ?, ?, ?, ?, ?, ?)''',
      [
        rate.id,
        rate.fromCurrencyId,
        rate.toCurrencyId,
        rate.rate,
        rate.buyRate,
        rate.sellRate,
        rate.recordedAt,
        rate.isCurrent ? 1 : 0,
      ],
    );
    return rate.id;
  }

  Future<void> setCurrentRate(String id, bool isCurrent) async {
    await _database.executor.runUpdate(
      '''UPDATE ${ExchangeRatesTable.tableName}
         SET ${ExchangeRatesTable.isCurrent} = ?
         WHERE ${ExchangeRatesTable.id} = ?''',
      [isCurrent ? 1 : 0, id],
    );
  }
}