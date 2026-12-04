import 'package:flutter_test/flutter_test.dart';
import 'package:decimal/decimal.dart';
import 'package:mercatto/features/exchange_rates/data/dto/currency_dto.dart';
import 'package:mercatto/features/exchange_rates/data/dto/exchange_rate_dto.dart';
import 'package:mercatto/features/exchange_rates/data/mappers/currency_mapper.dart';
import 'package:mercatto/features/exchange_rates/data/mappers/exchange_rate_mapper.dart';

void main() {
  group('CurrencyMapper', () {
    test('should roundtrip CurrencyDto -> CurrencyDomain -> CurrencyDto', () {
      final original = CurrencyDto(
        id: 'eur-id',
        code: 'EUR',
        name: 'Euro',
        symbol: '€',
        decimals: 2,
        isBase: false,
      );

      final domain = CurrencyMapper.toDomain(original);
      final roundtrip = CurrencyMapper.toDto(domain);

      expect(roundtrip.code, equals(original.code));
      expect(roundtrip.symbol, equals(original.symbol));
      expect(roundtrip.decimals, equals(original.decimals));
      expect(roundtrip.isBase, equals(original.isBase));
    });
  });

  group('ExchangeRateMapper', () {
    test('should roundtrip ExchangeRateDto -> ExchangeRate -> ExchangeRateDto', () {
      final original = ExchangeRateDto(
        id: 'rate-3',
        fromCurrencyId: 'USDT',
        toCurrencyId: 'CUP',
        rate: '121.00',
        buyRate: '120.50',
        sellRate: '121.50',
        recordedAt: '2026-12-04T12:00:00.000Z',
        isCurrent: true,
      );

      final domain = ExchangeRateMapper.toDomain(original);
      final roundtrip = ExchangeRateMapper.toDto(domain);

      expect(roundtrip.id, equals(original.id));
      expect(roundtrip.fromCurrencyId, equals(original.fromCurrencyId));
      expect(roundtrip.toCurrencyId, equals(original.toCurrencyId));
      expect(Decimal.parse(roundtrip.rate), equals(Decimal.parse(original.rate)));
      expect(Decimal.parse(roundtrip.buyRate), equals(Decimal.parse(original.buyRate)));
      expect(Decimal.parse(roundtrip.sellRate), equals(Decimal.parse(original.sellRate)));
      expect(roundtrip.recordedAt, equals(original.recordedAt));
      expect(roundtrip.isCurrent, equals(original.isCurrent));
    });
  });
}