/// Mapper entre ExchangeRateDto y ExchangeRate.

import 'package:decimal/decimal.dart';
import 'package:mercatto/features/exchange_rates/data/dto/exchange_rate_dto.dart';
import 'package:mercatto/features/exchange_rates/domain/entities/exchange_rate.dart';

class ExchangeRateMapper {
  /// Convierte un ExchangeRateDto a ExchangeRate.
  static ExchangeRate toDomain(ExchangeRateDto dto) => ExchangeRate(
    id: dto.id,
    fromCurrencyId: dto.fromCurrencyId,
    toCurrencyId: dto.toCurrencyId,
    rate: Decimal.parse(dto.rate),
    buyRate: Decimal.parse(dto.buyRate),
    sellRate: Decimal.parse(dto.sellRate),
    recordedAt: DateTime.parse(dto.recordedAt),
    isCurrent: dto.isCurrent,
  );

  /// Convierte un ExchangeRate a ExchangeRateDto.
  static ExchangeRateDto toDto(ExchangeRate domain) => ExchangeRateDto(
    id: domain.id,
    fromCurrencyId: domain.fromCurrencyId,
    toCurrencyId: domain.toCurrencyId,
    rate: domain.rate.toString(),
    buyRate: domain.buyRate.toString(),
    sellRate: domain.sellRate.toString(),
    recordedAt: domain.recordedAt.toIso8601String(),
    isCurrent: domain.isCurrent,
  );
}