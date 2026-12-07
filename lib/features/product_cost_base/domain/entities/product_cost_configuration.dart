/// Configuración de costo base de un producto.

library;

import 'package:decimal/decimal.dart';

class ProductCostConfiguration {
  final String productId;
  final CostSelectionCriteria criteria;
  final Decimal? manualCostPrice;
  final String? referenceSupplierId;
  final DateTime updatedAt;

  const ProductCostConfiguration({
    required this.productId,
    required this.criteria,
    this.manualCostPrice,
    this.referenceSupplierId,
    required this.updatedAt,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductCostConfiguration && runtimeType == other.runtimeType && productId == other.productId;

  @override
  int get hashCode => productId.hashCode;
}

/// Criterio para seleccionar el precio de compra que define el costo base.
enum CostSelectionCriteria {
  /// Más barato entre las referencias de competencia
  cheapest,
  /// Último registrado en compras
  latest,
  /// Selección manual por el usuario
  manual,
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

/// Resultado del cálculo del costo base.
class ProductBaseCostResult {
  final String productId;
  final CostSelectionCriteria criteria;
  final Decimal baseCostPrice;
  final String? referenceSupplierId;
  final DateTime calculatedAt;

  const ProductBaseCostResult({
    required this.productId,
    required this.criteria,
    required this.baseCostPrice,
    this.referenceSupplierId,
    required this.calculatedAt,
  });
}
