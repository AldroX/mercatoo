/// Proveedores de Riverpod para el feature de alertas de ganancia.

library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mercatto/features/profit_alerts/data/datasources/profit_alert_local_datasource.dart';
import 'package:mercatto/features/profit_alerts/domain/entities/profit_alert.dart';
import 'package:mercatto/features/profit_alerts/domain/repositories/profit_alert_repository.dart';
import 'package:mercatto/features/profit_alerts/domain/usecases/usecases.dart';

/// Proveedor del datasource local de alertas de ganancia.
final profitAlertLocalDatasourceProvider =
    Provider<ProfitAlertLocalDatasource>((ref) {
  throw UnimplementedError(
    'profitAlertLocalDatasourceProvider debe sobrescribirse en el bootstrap.',
  );
});

/// Proveedor del repositorio de alertas de ganancia.
final profitAlertRepositoryProvider =
    Provider<ProfitAlertRepository>((ref) {
  throw UnimplementedError(
    'profitAlertRepositoryProvider debe sobrescribirse en el bootstrap.',
  );
});

/// Proveedores de casos de uso.
final saveMinimumMarginConfigProvider =
    Provider<SaveMinimumMarginConfig>((ref) {
  return SaveMinimumMarginConfig(ref.watch(profitAlertRepositoryProvider));
});

final getMarginConfigForProductProvider =
    Provider<GetMarginConfigForProduct>((ref) {
  return GetMarginConfigForProduct(ref.watch(profitAlertRepositoryProvider));
});

final getAllMarginConfigsProvider =
    Provider<GetAllMarginConfigs>((ref) {
  return GetAllMarginConfigs(ref.watch(profitAlertRepositoryProvider));
});

final calculateProductMarginProvider =
    Provider<CalculateProductMargin>((ref) {
  return CalculateProductMargin(ref.watch(profitAlertRepositoryProvider));
});

final getActiveProfitAlertsProvider =
    Provider<GetActiveProfitAlerts>((ref) {
  return GetActiveProfitAlerts(ref.watch(profitAlertRepositoryProvider));
});

final resolveProfitAlertProvider =
    Provider<ResolveProfitAlert>((ref) {
  return ResolveProfitAlert(ref.watch(profitAlertRepositoryProvider));
});

final resolveAllProfitAlertsProvider =
    Provider<ResolveAllProfitAlerts>((ref) {
  return ResolveAllProfitAlerts(ref.watch(profitAlertRepositoryProvider));
});

final calculateAllProductMarginsProvider =
    Provider<CalculateAllProductMargins>((ref) {
  return CalculateAllProductMargins(ref.watch(profitAlertRepositoryProvider));
});

/// Estado de las alertas de ganancia.
class ProfitAlertState {
  final List<ProfitAlert> activeAlerts;
  final bool isLoading;
  final String? error;

  const ProfitAlertState({
    this.activeAlerts = const [],
    this.isLoading = false,
    this.error,
  });

  ProfitAlertState copyWith({
    List<ProfitAlert>? activeAlerts,
    bool? isLoading,
    String? error,
  }) {
    return ProfitAlertState(
      activeAlerts: activeAlerts ?? this.activeAlerts,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notificador de alertas de ganancia.
class ProfitAlertNotifier extends StateNotifier<ProfitAlertState> {
  final GetActiveProfitAlerts _getActiveProfitAlerts;

  ProfitAlertNotifier(this._getActiveProfitAlerts)
      : super(const ProfitAlertState());

  Future<void> loadAlerts() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _getActiveProfitAlerts();
      result.fold(
        (failure) => state =
            state.copyWith(isLoading: false, error: failure.message),
        (alerts) => state =
            state.copyWith(isLoading: false, activeAlerts: alerts),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

/// Proveedor del notificador de alertas de ganancia.
final profitAlertNotifierProvider =
    StateNotifierProvider<ProfitAlertNotifier, ProfitAlertState>((ref) {
  final useCase = ref.watch(getActiveProfitAlertsProvider);
  return ProfitAlertNotifier(useCase);
});
