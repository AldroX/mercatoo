/// DTO de Producto para la capa de datos.
import 'package:decimal/decimal.dart';

class ProductDto {
  final String id;
  final String name;
  final String? categoryId;
  final String unitId;
  final bool isBasic;
  final String stockMin;
  final String? minProfitPct;

  const ProductDto({
    required this.id,
    required this.name,
    this.categoryId,
    required this.unitId,
    required this.isBasic,
    required this.stockMin,
    this.minProfitPct,
  });

  factory ProductDto.fromMap(Map<String, dynamic> map) => ProductDto(
    id: map['id'] as String,
    name: map['name'] as String,
    categoryId: map['category_id'] as String?,
    unitId: map['unit_id'] as String,
    isBasic: map['is_basic'] == 1,
    stockMin: map['stock_min'].toString(),
    minProfitPct: map['min_profit_pct'] as String?,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'category_id': categoryId,
    'unit_id': unitId,
    'is_basic': isBasic ? 1 : 0,
    'stock_min': stockMin,
    'min_profit_pct': minProfitPct,
  };
}