/// DTO de Movimiento de Inventario para la capa de datos.
import 'package:decimal/decimal.dart';

class StockMovementDto {
  final String id;
  final String productId;
  final String type; // entry, exit, adjustment
  final String quantity;
  final String date; // ISO8601
  final String? reference;
  final String? referenceId;
  final String? notes;

  const StockMovementDto({
    required this.id,
    required this.productId,
    required this.type,
    required this.quantity,
    required this.date,
    this.reference,
    this.referenceId,
    this.notes,
  });

  factory StockMovementDto.fromMap(Map<String, dynamic> map) =>
      StockMovementDto(
        id: map['id'] as String,
        productId: map['product_id'] as String,
        type: map['type'] as String,
        quantity: map['quantity'] as String,
        date: map['date'] as String,
        reference: map['reference'] as String?,
        referenceId: map['reference_id'] as String?,
        notes: map['notes'] as String?,
      );

  Map<String, dynamic> toMap() => {
    'id': id,
    'product_id': productId,
    'type': type,
    'quantity': quantity,
    'date': date,
    'reference': reference,
    'reference_id': referenceId,
    'notes': notes,
  };
}
