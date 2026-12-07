/// Proveedores de Riverpod para el feature de costo base de productos.

library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mercatto/features/product_cost_base/data/datasources/product_cost_base_local_datasource.dart';
import 'package:mercatto/features/product_cost_base/domain/entities/product_cost_configuration.dart';
import 'package:mercatto/features/product_cost_base/domain/repositories/product_cost_base_repository.dart';
import 'package:mercatto/features/product_cost_base/domain/usecases/usecases.dart';

/// Proveedor del datasource local de costo base.
final productCostBaseLocalDatasourceProvider = Provider<ProductCostBaseLocalDatasource>((ref) {
  throw UnimplementedError(
    'productCostBaseLocalDatasourceProvider debe sobrescribirse en el bootstrap.',
  );
});

/// Proveedor del repositorio de costo base.
final productCostBaseRepositoryProvider = Provider<ProductCostBaseRepository>((ref) {
  throw UnimplementedError(
    'productCostBaseRepositoryProvider debe sobrescribirse en el bootstrap.',
  );
});

/// Proveedor del caso de uso SelectProductPriceCriteria.
final selectProductPriceCriteriaProvider = Provider<SelectProductPriceCriteria>((ref) {
  return SelectProductPriceCriteria(ref.watch(productCostBaseRepositoryProvider));
});

/// Proveedor del caso de uso CalculateProductBaseCost.
final calculateProductBaseCostProvider = Provider<CalculateProductBaseCost>((ref) {
  return CalculateProductBaseCost(ref.watch(productCostBaseRepositoryProvider));
});

/// Estado del costo base de producto.
class ProductCostBaseState {
  final ProductCostConfiguration? config;
  final bool isLoading;
  final String? error;

  const ProductCostBaseState({
    this.config,
    this.isLoading = false,
    this.error,
  });

  ProductCostBaseState copyWith({
    ProductCostConfiguration? config,
    bool? isLoading,
    String? error,
  }) {
    return ProductCostBaseState(
      config: config ?? this.config,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notificador de costo base.
class ProductCostBaseNotifier extends StateNotifier<ProductCostBaseState> {
  ProductCostBaseNotifier() : super(const ProductCostBaseState());

  Future<void> loadConfig(String productId,
      ProductCostBaseRepository repository) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final config = await repository.getConfiguration(productId);
      state = state.copyWith(isLoading: false, config: config);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> saveConfig(ProductCostConfiguration config,
      ProductCostBaseRepository repository) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await repository.saveConfiguration(config);
      state = state.copyWith(isLoading: false, config: config);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

/// Proveedor del notificador de costo base.
final productCostBaseNotifierProvider =
    StateNotifierProvider<ProductCostBaseNotifier, ProductCostBaseState>((ref) {
      return ProductCostBaseNotifier();
    });
