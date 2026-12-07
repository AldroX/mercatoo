/// Proveedores de Riverpod para el feature inventario.

library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mercatto/core/errors/either.dart';
import 'package:mercatto/features/inventory/data/datasources/stock_local_datasource.dart';
import 'package:mercatto/features/inventory/domain/entities/stock.dart';
import 'package:mercatto/features/inventory/domain/entities/stock_movement.dart';
import 'package:mercatto/features/inventory/domain/repositories/stock_repository.dart';
import 'package:mercatto/features/inventory/domain/usecases/usecases.dart';

/// Proveedor del datasource local de inventario.
final stockLocalDatasourceProvider = Provider<StockLocalDatasource>((ref) {
  throw UnimplementedError(
    'stockLocalDatasourceProvider debe sobrescribirse en el bootstrap.',
  );
});

/// Proveedor del repositorio de inventario.
final stockRepositoryProvider = Provider<StockRepository>((ref) {
  throw UnimplementedError(
    'stockRepositoryProvider debe sobrescribirse en el bootstrap.',
  );
});

/// Proveedores de casos de uso.
final getAllStockProvider = Provider<GetAllStock>((ref) {
  return GetAllStock(ref.watch(stockRepositoryProvider));
});

final getStockByProductProvider = Provider<GetStockByProduct>((ref) {
  return GetStockByProduct(ref.watch(stockRepositoryProvider));
});

final registerStockProvider = Provider<RegisterStock>((ref) {
  return RegisterStock(ref.watch(stockRepositoryProvider));
});

final registerMovementProvider = Provider<RegisterMovement>((ref) {
  return RegisterMovement(ref.watch(stockRepositoryProvider));
});

final adjustStockProvider = Provider<AdjustStock>((ref) {
  return AdjustStock(ref.watch(stockRepositoryProvider));
});

final getMovementsByDateRangeProvider = Provider<GetMovementsByDateRange>((ref) {
  return GetMovementsByDateRange(ref.watch(stockRepositoryProvider));
});

final getMovementsByProductProvider = Provider<GetMovementsByProduct>((ref) {
  return GetMovementsByProduct(ref.watch(stockRepositoryProvider));
});

/// Estado del stock.
class StockState {
  final List<Stock> stockItems;
  final bool isLoading;
  final String? error;

  const StockState({
    this.stockItems = const [],
    this.isLoading = false,
    this.error,
  });

  StockState copyWith({
    List<Stock>? stockItems,
    bool? isLoading,
    String? error,
  }) {
    return StockState(
      stockItems: stockItems ?? this.stockItems,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notificador de stock.
class StockNotifier extends StateNotifier<StockState> {
  final GetAllStock _getAllStock;

  StockNotifier(this._getAllStock) : super(const StockState());

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _getAllStock();
      result.fold(
        (failure) => state = state.copyWith(isLoading: false, error: failure.message),
        (stockItems) => state = state.copyWith(isLoading: false, stockItems: stockItems),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

/// Proveedor del notificador de stock.
final stockNotifierProvider =
    StateNotifierProvider<StockNotifier, StockState>((ref) {
      final useCase = ref.watch(getAllStockProvider);
      return StockNotifier(useCase);
    });
