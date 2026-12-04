import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:decimal/decimal.dart';
import 'package:mercatto/features/exchange_rates/data/datasources/exchange_rate_local_datasource.dart';
import 'package:mercatto/features/exchange_rates/data/repositories/exchange_rate_repository_impl.dart';
import 'package:mercatto/features/exchange_rates/data/dto/currency_dto.dart';
import 'package:mercatto/features/exchange_rates/data/dto/exchange_rate_dto.dart';
import 'package:mercatto/features/exchange_rates/domain/entities/exchange_rate.dart';

class MockExchangeRateLocalDatasource extends Mock
    implements ExchangeRateLocalDatasource {}

void main() {
  setUpAll(() {
    registerFallbackValue(ExchangeRateDto(
      id: 'fallback',
      fromCurrencyId: 'USD',
      toCurrencyId: 'CUP',
      rate: '0',
      buyRate: '0',
      sellRate: '0',
      recordedAt: '2026-01-01T00:00:00.000Z',
      isCurrent: false,
    ));
  });

  group('ExchangeRateRepositoryImpl', () {
    late ExchangeRateRepositoryImpl repository;
    late MockExchangeRateLocalDatasource mockDatasource;

    setUp(() {
      mockDatasource = MockExchangeRateLocalDatasource();
      repository = ExchangeRateRepositoryImpl(mockDatasource);
    });

    test('getCurrencies should return list from datasource', () async {
      final dtos = [
        CurrencyDto(
          id: 'cup', code: 'CUP', name: 'Peso Cubano', symbol: '₱',
          decimals: 2, isBase: true,
        ),
      ];

      when(() => mockDatasource.getAllCurrencies()).thenAnswer((_) async => dtos);

      final result = await repository.getCurrencies();

      expect(result, hasLength(1));
      expect(result[0].code, equals('CUP'));
      expect(result[0].isBase, isTrue);

      verify(() => mockDatasource.getAllCurrencies()).called(1);
    });

    test('getCurrentRate should return null when not found', () async {
      when(() => mockDatasource.getCurrentRate('USD', 'CUP'))
          .thenAnswer((_) async => null);

      final result = await repository.getCurrentRate('USD', 'CUP');

      expect(result, isNull);
    });

    test('recordExchangeRate should return id', () async {
      final rate = ExchangeRate(
        id: 'r1', fromCurrencyId: 'USD', toCurrencyId: 'CUP',
        rate: Decimal.parse('120.50'),
        buyRate: Decimal.parse('120.00'),
        sellRate: Decimal.parse('121.00'),
        recordedAt: DateTime(2026, 12, 4, 10, 0, 0),
        isCurrent: true,
      );

      when(() => mockDatasource.insertExchangeRate(any()))
          .thenAnswer((_) async => 'r1');

      final result = await repository.recordExchangeRate(rate);

      expect(result, equals('r1'));
    });
  });
}