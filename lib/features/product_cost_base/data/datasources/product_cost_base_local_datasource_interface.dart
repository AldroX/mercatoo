/// Contrato del datasource local de configuración de costo base.

library;

import 'package:mercatto/features/product_cost_base/domain/entities/product_cost_configuration.dart';

abstract class ProductCostBaseLocalDatasourceInterface {
  Future<ProductCostConfiguration?> getConfiguration(String productId);
  Future<String> saveConfiguration(ProductCostConfiguration config);
}
