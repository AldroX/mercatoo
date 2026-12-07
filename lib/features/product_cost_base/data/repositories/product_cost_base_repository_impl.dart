/// Implementación del repositorio de configuración de costo base.

library;

import 'package:mercatto/features/product_cost_base/data/datasources/product_cost_base_local_datasource_interface.dart';
import 'package:mercatto/features/product_cost_base/domain/entities/product_cost_configuration.dart';
import 'package:mercatto/features/product_cost_base/domain/repositories/product_cost_base_repository.dart';

class ProductCostBaseRepositoryImpl implements ProductCostBaseRepository {
  final ProductCostBaseLocalDatasourceInterface _datasource;

  ProductCostBaseRepositoryImpl(this._datasource);

  @override
  Future<ProductCostConfiguration?> getConfiguration(String productId) async {
    return await _datasource.getConfiguration(productId);
  }

  @override
  Future<String> saveConfiguration(ProductCostConfiguration config) async {
    return await _datasource.saveConfiguration(config);
  }
}
