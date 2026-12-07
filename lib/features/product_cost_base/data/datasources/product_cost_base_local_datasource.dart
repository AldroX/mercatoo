/// Implementación en memoria del datasource de configuración de costo base.

library;

import 'package:mercatto/features/product_cost_base/data/datasources/product_cost_base_local_datasource_interface.dart';
import 'package:mercatto/features/product_cost_base/domain/entities/product_cost_configuration.dart';

class ProductCostBaseLocalDatasource implements ProductCostBaseLocalDatasourceInterface {
  final Map<String, ProductCostConfiguration> _configs = {};

  @override
  Future<ProductCostConfiguration?> getConfiguration(String productId) async {
    return _configs[productId];
  }

  @override
  Future<String> saveConfiguration(ProductCostConfiguration config) async {
    _configs[config.productId] = config;
    return config.productId;
  }
}
