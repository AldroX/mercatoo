/// Mapper entre CurrencyDto y CurrencyDomain.

import 'package:mercatto/core/money/money.dart';
import 'package:mercatto/features/exchange_rates/data/dto/currency_dto.dart';
import 'package:mercatto/features/exchange_rates/domain/entities/currency.dart';

class CurrencyMapper {
  /// Convierte un CurrencyDto a CurrencyDomain.
  static CurrencyDomain toDomain(CurrencyDto dto) => CurrencyDomain(
    Currency(
      code: dto.code,
      symbol: dto.symbol,
      decimals: dto.decimals,
      isBase: dto.isBase,
    ),
  );

  /// Convierte un CurrencyDomain a CurrencyDto.
  static CurrencyDto toDto(CurrencyDomain domain) => CurrencyDto(
    id: domain.id,
    code: domain.code,
    name: domain.name,
    symbol: domain.symbol,
    decimals: domain.decimals,
    isBase: domain.isBase,
  );
}