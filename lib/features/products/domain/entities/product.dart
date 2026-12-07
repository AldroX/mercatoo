/// Entidad Product con referencia a categoría, unidad y configuración de costo base.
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
  final Decimal? baseCostPrice;
  final String? costSelectionCriteria;
  final String? costReferenceSupplierId;

  const Product({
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
    baseCostPrice: map['base_cost_price'] != null
        ? Decimal.parse(map['base_cost_price'].toString())
        : null,
    costSelectionCriteria: map['cost_selection_criteria'] as String?,
    costReferenceSupplierId: map['cost_reference_supplier_id'] as String?,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'category_id': categoryId,
    'unit_id': unitId,
    'is_basic': isBasic ? 1 : 0,
    'stock_min': stockMin.toString(),
    'min_profit_pct': minProfitPct?.toString(),
    'base_cost_price': baseCostPrice?.toString(),
    'cost_selection_criteria': costSelectionCriteria,
    'cost_reference_supplier_id': costReferenceSupplierId,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Criterios para seleccionar el precio de compra que define el costo base.
enum CostSelectionCriteria {
  cheapest,    // Más barato entre las referencias de competencia
  latest,      // Último registrado en compras
  manual,      // Selección manual por el usuario
}

extension CostSelectionCriteriaExtension on CostSelectionCriteria {
  String get label {
    switch (this) {
      case CostSelectionCriteria.cheapest:
        return 'Más barato';
      case CostSelectionCriteria.latest:
        return 'Último registrado';
      case CostSelectionCriteria.manual:
        return 'Selección manual';
    }
  }

  String get description {
    switch (this) {
      case CostSelectionCriteria.cheapest:
        return 'Usa el precio de compra más barato entre las referencias de competencia';
      case CostSelectionCriteria.latest:
        return 'Usa el precio de la última compra registrada';
      case CostSelectionCriteria.manual:
        return 'Usa el costo base definido manualmente';
    }
  }
}