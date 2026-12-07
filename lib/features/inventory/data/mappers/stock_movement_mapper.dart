/// Mapper entre StockMovementDto y StockMovement.

library;

import 'package:decimal/decimal.dart';

import 'package:mercatto/features/inventory/data/dto/stock_movement_dto.dart';
import 'package:mercatto/features/inventory/domain/entities/stock_movement.dart';

class StockMovementMapper {
  static StockMovement toDomain(StockMovementDto dto) => StockMovement(
    id: dto.id,
    productId: dto.productId,
    type: _parseMovementType(dto.type),
    quantity: Decimal.parse(dto.quantity),
    date: DateTime.parse(dto.date),
    reference: dto.reference,
    referenceId: dto.referenceId,
    notes: dto.notes,
  );

  static StockMovementDto toDto(StockMovement domain) => StockMovementDto(
    id: domain.id,
    productId: domain.productId,
    type: _movementTypeToString(domain.type),
    quantity: domain.quantity.toString(),
    date: domain.date.toIso8601String(),
    reference: domain.reference,
    referenceId: domain.referenceId,
    notes: domain.notes,
  );

  static MovementType _parseMovementType(String type) {
    switch (type.toLowerCase()) {
      case 'entry':
        return MovementType.entry;
      case 'exit':
        return MovementType.exit;
      case 'adjustment':
        return MovementType.adjustment;
      default:
        return MovementType.entry;
    }
  }

  static String _movementTypeToString(MovementType type) {
    switch (type) {
      case MovementType.entry:
        return 'entry';
      case MovementType.exit:
        return 'exit';
      case MovementType.adjustment:
        return 'adjustment';
    }
  }
}
