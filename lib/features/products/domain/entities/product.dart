/// Entidad Product con referencia a categoría y unidad.
library;

import 'package:decimal/decimal.dart';

class Product {
  final String id;
  final String name;
  final String? categoryId;
  final String unitId;
  final bool isBasic;
  final Decimal stockMin;
  final Decimal? minProfitPct;

  const Product({
    required this.id,
    required this.name,
    this.categoryId,
    required this.unitId,
    required this.isBasic,
    required this.stockMin,
    this.minProfitPct,
  });

  factory Product.fromMap(Map<String, dynamic> map) => Product(
    id: map['id'] as String,
    name: map['name'] as String,
    categoryId: map['category_id'] as String?,
    unitId: map['unit_id'] as String,
    isBasic: map['is_basic'] == 1,
    stockMin: Decimal.parse(map['stock_min'].toString()),
    minProfitPct: map['min_profit_pct'] != null
        ? Decimal.parse(map['min_profit_pct'].toString())
        : null,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'category_id': categoryId,
    'unit_id': unitId,
    'is_basic': isBasic ? 1 : 0,
    'stock_min': stockMin.toString(),
    'min_profit_pct': minProfitPct?.toString(),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}