/// Contrato de repositorio para configuración de costo base de productos.

library;

import 'package:mercatto/features/product_cost_base/domain/entities/product_cost_configuration.dart';

abstract class ProductCostBaseRepository {
  Future<ProductCostConfiguration?> getConfiguration(String productId);
  Future<String> saveConfiguration(ProductCostConfiguration config);
}
