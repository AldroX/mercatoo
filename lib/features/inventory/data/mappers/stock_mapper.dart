/// Mapper entre StockDto y Stock.

library;

import 'package:decimal/decimal.dart';

import 'package:mercatto/features/inventory/data/dto/stock_dto.dart';
import 'package:mercatto/features/inventory/domain/entities/stock.dart';

class StockMapper {
  static Stock toDomain(StockDto dto) => Stock(
    id: dto.id,
    productId: dto.productId,
    quantity: Decimal.parse(dto.quantity),
    unit: dto.unit,
    lastUpdated: DateTime.parse(dto.lastUpdated),
  );

  static StockDto toDto(Stock domain) => StockDto(
    id: domain.id,
    productId: domain.productId,
    quantity: domain.quantity.toString(),
    unit: domain.unit,
    lastUpdated: domain.lastUpdated.toIso8601String(),
  );
}
