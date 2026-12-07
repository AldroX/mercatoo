/// Proveedores de Riverpod para el feature combos.

library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mercatto/core/errors/either.dart';
import 'package:mercatto/features/combos/data/datasources/combo_local_datasource.dart';
import 'package:mercatto/features/combos/domain/entities/combo.dart';
import 'package:mercatto/features/combos/domain/entities/combo_cost_snapshot.dart';
import 'package:mercatto/features/combos/domain/entities/combo_item.dart';
import 'package:mercatto/features/combos/domain/repositories/combo_repository.dart';
import 'package:mercatto/features/combos/domain/usecases/usecases.dart';

/// Proveedor del datasource local de combos.
final comboLocalDatasourceProvider = Provider<ComboLocalDatasource>((ref) {
  throw UnimplementedError(
    'comboLocalDatasourceProvider debe sobrescribirse en el bootstrap.',
  );
});

/// Proveedor del repositorio de combos.
final comboRepositoryProvider = Provider<ComboRepository>((ref) {
  throw UnimplementedError(
    'comboRepositoryProvider debe sobrescribirse en el bootstrap.',
  );
});

/// Proveedores de casos de uso.
final getAllCombosProvider = Provider<GetAllCombos>((ref) {
  return GetAllCombos(ref.watch(comboRepositoryProvider));
});

final getComboByIdProvider = Provider<GetComboById>((ref) {
  return GetComboById(ref.watch(comboRepositoryProvider));
});

final createComboProvider = Provider<CreateCombo>((ref) {
  return CreateCombo(ref.watch(comboRepositoryProvider));
});

final updateComboProvider = Provider<UpdateCombo>((ref) {
  return UpdateCombo(ref.watch(comboRepositoryProvider));
});

final deleteComboProvider = Provider<DeleteCombo>((ref) {
  return DeleteCombo(ref.watch(comboRepositoryProvider));
});

final addComboItemProvider = Provider<AddComboItem>((ref) {
  return AddComboItem(ref.watch(comboRepositoryProvider));
});

final updateComboItemProvider = Provider<UpdateComboItem>((ref) {
  return UpdateComboItem(ref.watch(comboRepositoryProvider));
});

final deleteComboItemProvider = Provider<DeleteComboItem>((ref) {
  return DeleteComboItem(ref.watch(comboRepositoryProvider));
});

final calculateComboTotalsProvider = Provider<CalculateComboTotals>((ref) {
  return CalculateComboTotals(ref.watch(comboRepositoryProvider));
});

final setComboItemProfitMarginProvider =
    Provider<SetComboItemProfitMargin>((ref) {
  return SetComboItemProfitMargin(ref.watch(comboRepositoryProvider));
});

final setComboDefaultProfitMarginProvider =
    Provider<SetComboDefaultProfitMargin>((ref) {
  return SetComboDefaultProfitMargin(ref.watch(comboRepositoryProvider));
});

final calculateComboCostWithExchangeRateProvider =
    Provider<CalculateComboCostWithExchangeRate>((ref) {
  return CalculateComboCostWithExchangeRate(ref.watch(comboRepositoryProvider));
});

final saveComboCostSnapshotProvider =
    Provider<SaveComboCostSnapshot>((ref) {
  return SaveComboCostSnapshot(ref.watch(comboRepositoryProvider));
});

final getComboCostSnapshotsProvider =
    Provider<GetComboCostSnapshots>((ref) {
  return GetComboCostSnapshots(ref.watch(comboRepositoryProvider));
});

final getLatestComboCostSnapshotProvider =
    Provider<GetLatestComboCostSnapshot>((ref) {
  return GetLatestComboCostSnapshot(ref.watch(comboRepositoryProvider));
});

/// Resultado asincrónico para calcular totales de un combo.
final comboTotalsProvider =
    FutureProvider.family<ComboCalculationResult, String>((ref, comboId) async {
      final useCase = ref.watch(calculateComboTotalsProvider);
      final result = await useCase(comboId);
      return result.fold(
        (failure) => throw Exception(failure.message),
        (result) => result,
      );
    });

/// Resultado asincrónico para calcular costo de un combo con una tasa específica.
final comboCostWithRateProvider =
    FutureProvider.family<ComboCostSnapshot, String>((ref, comboId) async {
      // Necesitamos el exchangeRateId, por ahora usamos un placeholder
      // Esto se llamará desde la UI con el exchangeRateId específico
      throw UnimplementedError(
        'Usar calculateComboCostWithExchangeRateProvider directamente con exchangeRateId',
      );
    });

/// Proveedor para obtener los snapshots de costo de un combo.
final comboCostSnapshotsProvider =
    FutureProvider.family<List<ComboCostSnapshot>, String>((ref, comboId) async {
      final useCase = ref.watch(getComboCostSnapshotsProvider);
      final result = await useCase(comboId);
      return result.fold(
        (failure) => throw Exception(failure.message),
        (result) => result,
      );
    });

/// Proveedor para obtener el snapshot de costo más reciente de un combo.
final latestComboCostSnapshotProvider =
    FutureProvider.family<ComboCostSnapshot?, String>((ref, comboId) async {
      final useCase = ref.watch(getLatestComboCostSnapshotProvider);
      final result = await useCase(comboId);
      return result.fold(
        (failure) => null,
        (result) => result,
      );
    });

/// Estado de la lista de combos.
class CombosState {
  final List<Combo> combos;
  final bool isLoading;
  final String? error;

  const CombosState({
    this.combos = const [],
    this.isLoading = false,
    this.error,
  });

  CombosState copyWith({
    List<Combo>? combos,
    bool? isLoading,
    String? error,
  }) {
    return CombosState(
      combos: combos ?? this.combos,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notificador de combos.
class CombosNotifier extends StateNotifier<CombosState> {
  final GetAllCombos _getAllCombos;

  CombosNotifier(this._getAllCombos) : super(const CombosState());

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _getAllCombos();
      result.fold(
        (failure) =>
            state = state.copyWith(isLoading: false, error: failure.message),
        (combos) =>
            state = state.copyWith(isLoading: false, combos: combos),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

/// Proveedor del notificador de combos.
final combosNotifierProvider =
    StateNotifierProvider<CombosNotifier, CombosState>((ref) {
      final useCase = ref.watch(getAllCombosProvider);
      return CombosNotifier(useCase);
    });
