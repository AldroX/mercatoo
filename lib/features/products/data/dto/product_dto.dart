/// DTO de Producto para la capa de datos.
library;

import 'package:decimal/decimal.dart';

class ProductDto {
  final String id;
  final String name;
  final String? categoryId;
  final String unitId;
  final bool isBasic;
  final String stockMin;
  final String? minProfitPct;
  final String? baseCostPrice;
  final String? costSelectionCriteria;
  final String? costReferenceSupplierId;

  const ProductDto({
    required this.id,
    required this.name,
    this.categoryId,
    required this.unitId,
    required this.isBasic,
    required this.stockMin,
    this.minProfitPct,
    this.baseCostPrice,
    this.costSelectionCriteria,
    this.costReferenceSupplierId,
  });

  factory ProductDto.fromMap(Map<String, dynamic> map) => ProductDto(
    id: map['id'] as String,
    name: map['name'] as String,
    categoryId: map['category_id'] as String?,
    unitId: map['unit_id'] as String,
    isBasic: map['is_basic'] == 1,
    stockMin: map['stock_min'].toString(),
    minProfitPct: map['min_profit_pct'] as String?,
    baseCostPrice: map['base_cost_price'] as String?,
    costSelectionCriteria: map['cost_selection_criteria'] as String?,
    costReferenceSupplierId: map['cost_reference_supplier_id'] as String?,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'category_id': categoryId,
    'unit_id': unitId,
    'is_basic': isBasic ? 1 : 0,
    'stock_min': stockMin,
    'min_profit_pct': minProfitPct,
    'base_cost_price': baseCostPrice,
    'cost_selection_criteria': costSelectionCriteria,
    'cost_reference_supplier_id': costReferenceSupplierId,
  };
}