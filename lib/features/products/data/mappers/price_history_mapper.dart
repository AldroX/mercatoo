/// Mapper entre PriceHistoryDto y PriceHistory.
library;

import 'package:decimal/decimal.dart';

import 'package:mercatto/features/products/data/dto/price_history_dto.dart';
import 'package:mercatto/features/products/domain/entities/price_history.dart';

class PriceHistoryMapper {
  static PriceHistory toDomain(PriceHistoryDto dto) => PriceHistory(
    id: dto.id,
    productId: dto.productId,
    commerceName: dto.commerceName,
    purchasePrice: Decimal.parse(dto.purchasePrice),
    date: DateTime.parse(dto.date),
    isCurrent: dto.isCurrent,
  );

  static PriceHistoryDto toDto(PriceHistory domain) => PriceHistoryDto(
    id: domain.id,
    productId: domain.productId,
    commerceName: domain.commerceName,
    purchasePrice: domain.purchasePrice.toString(),
    date: domain.date.toIso8601String(),
    isCurrent: domain.isCurrent,
  );
}
