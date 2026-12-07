/// Casos de uso para selección de precio de compra base.

library;

import 'package:decimal/decimal.dart';
import 'package:mercatto/core/errors/either.dart';
import '../entities/product_cost_configuration.dart';
import '../repositories/product_cost_base_repository.dart';

/// Caso de uso: seleccionar criterio de precio de compra para un producto.
class SelectProductPriceCriteria {
  final ProductCostBaseRepository repository;

  SelectProductPriceCriteria(this.repository);

  Future<Either<Failure, String>> call(
    String productId,
    CostSelectionCriteria criteria, {
    Decimal? manualCostPrice,
    String? referenceSupplierId,
  }) async {
    try {
      final config = ProductCostConfiguration(
        productId: productId,
        criteria: criteria,
        manualCostPrice: manualCostPrice,
        referenceSupplierId: referenceSupplierId,
        updatedAt: DateTime.now(),
      );
      final id = await repository.saveConfiguration(config);
      return right(id);
    } catch (e) {
      return left(Failure.database(message: 'Error guardando criterio: $e'));
    }
  }
}

/// Caso de uso: calcular costo base según el criterio seleccionado.
class CalculateProductBaseCost {
  final ProductCostBaseRepository repository;

  CalculateProductBaseCost(this.repository);

  Future<Either<Failure, ProductBaseCostResult>> call(String productId) async {
    try {
      final config = await repository.getConfiguration(productId);
      if (config == null) {
        return left(Failure.database(message: 'No hay configuración de costo para el producto: $productId'));
      }

      switch (config.criteria) {
        case CostSelectionCriteria.manual:
          if (config.manualCostPrice == null) {
            return left(Failure.database(message: 'No hay costo base manual definido'));
          }
          return right(ProductBaseCostResult(
            productId: productId,
            criteria: config.criteria,
            baseCostPrice: config.manualCostPrice!,
            referenceSupplierId: config.referenceSupplierId,
            calculatedAt: config.updatedAt,
          ));
        case CostSelectionCriteria.latest:
          // Debería obtener la última compra del producto
          // Por ahora devolvemos el costo manual o null
          return left(Failure.database(message: 'Criterio "último registrado" requiere integración con compras'));
        case CostSelectionCriteria.cheapest:
          // Debería obtener la referencia de competencia más barata
          return left(Failure.database(message: 'Criterio "más barato" requiere integración con referencias de competencia'));
      }
    } catch (e) {
      return left(Failure.database(message: 'Error calculando costo base: $e'));
    }
  }
}
