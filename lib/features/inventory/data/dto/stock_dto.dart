/// DTO de Stock para la capa de datos.
import 'package:decimal/decimal.dart';

class StockDto {
  final String id;
  final String productId;
  final String quantity;
  final String unit;
  final String lastUpdated; // ISO8601

  const StockDto({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.unit,
    required this.lastUpdated,
  });

  factory StockDto.fromMap(Map<String, dynamic> map) => StockDto(
    id: map['id'] as String,
    productId: map['product_id'] as String,
    quantity: map['quantity'] as String,
    unit: map['unit'] as String,
    lastUpdated: map['last_updated'] as String,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'product_id': productId,
    'quantity': quantity,
    'unit': unit,
    'last_updated': lastUpdated,
  };
}
