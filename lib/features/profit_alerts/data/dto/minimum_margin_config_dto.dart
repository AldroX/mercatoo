/// DTO de configuración de margen mínimo para la capa de datos.
import 'package:decimal/decimal.dart';

class MinimumMarginConfigDto {
  final String id;
  final String? productId;
  final String minMarginPct;
  final String isActive;
  final String createdAt;
  final String? updatedAt;

  const MinimumMarginConfigDto({
    required this.id,
    this.productId,
    required this.minMarginPct,
    required this.isActive,
    required this.createdAt,
    this.updatedAt,
  });

  factory MinimumMarginConfigDto.fromMap(Map<String, dynamic> map) =>
      MinimumMarginConfigDto(
        id: map['id'] as String,
        productId: map['product_id'] as String?,
        minMarginPct: map['min_margin_pct'] as String,
        isActive: map['is_active'] as String,
        createdAt: map['created_at'] as String,
        updatedAt: map['updated_at'] as String?,
      );

  Map<String, dynamic> toMap() => {
    'id': id,
    'product_id': productId,
    'min_margin_pct': minMarginPct,
    'is_active': isActive,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };
}
