/// Proveedores de Riverpod para el feature exchange_rates.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mercatto/features/exchange_rates/data/datasources/exchange_rate_local_datasource.dart';
import 'package:mercatto/features/exchange_rates/domain/entities/currency.dart';
import 'package:mercatto/features/exchange_rates/domain/entities/exchange_rate.dart';
import 'package:mercatto/features/exchange_rates/domain/repositories/exchange_rate_repository.dart';
import 'package:mercatto/features/exchange_rates/domain/usecases/get_currencies.dart';
import 'package:mercatto/features/exchange_rates/domain/usecases/get_current_rate.dart';
import 'package:mercatto/features/exchange_rates/domain/usecases/get_rate_history.dart';
import 'package:mercatto/features/exchange_rates/domain/usecases/record_exchange_rate.dart';

/// Proveedor del datasource local.
final exchangeRateLocalDatasourceProvider = Provider<ExchangeRateLocalDatasource>((ref) {
  throw UnimplementedError(
    'exchangeRateLocalDatasourceProvider debe sobrescribirse en el bootstrap '
    'con una instancia real de ExchangeRateLocalDatasource.',
  );
});

/// Proveedor del repositorio de exchange rates.
final exchangeRateRepositoryProvider = Provider<ExchangeRateRepository>((ref) {
  throw UnimplementedError(
    'exchangeRateRepositoryProvider debe sobrescribirse en el bootstrap '
    'con una instancia real de ExchangeRateRepositoryImpl.',
  );
});

/// Proveedor del caso de uso GetCurrencies.
final getCurrenciesProvider = Provider<GetCurrencies>((ref) {
  final repo = ref.watch(exchangeRateRepositoryProvider);
  return GetCurrencies(repo);
});

/// Proveedor del caso de uso GetCurrentRate.
final getCurrentRateProvider = Provider<GetCurrentRate>((ref) {
  final repo = ref.watch(exchangeRateRepositoryProvider);
  return GetCurrentRate(repo);
});

/// Proveedor del caso de uso GetRateHistory.
final getRateHistoryProvider = Provider<GetRateHistory>((ref) {
  final repo = ref.watch(exchangeRateRepositoryProvider);
  return GetRateHistory(repo);
});

/// Proveedor del caso de uso RecordExchangeRate.
final recordExchangeRateProvider = Provider<RecordExchangeRate>((ref) {
  final repo = ref.watch(exchangeRateRepositoryProvider);
  return RecordExchangeRate(repo);
});

/// Estado de las monedas disponibles.
class CurrenciesState {
  final List<CurrencyDomain> currencies;
  final bool isLoading;
  final String? error;

  const CurrenciesState({
    this.currencies = const [],
    this.isLoading = false,
    this.error,
  });

  CurrenciesState copyWith({
    List<CurrencyDomain>? currencies,
    bool? isLoading,
    String? error,
  }) {
    return CurrenciesState(
      currencies: currencies ?? this.currencies,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notificador de monedas.
class CurrenciesNotifier extends StateNotifier<CurrenciesState> {
  final GetCurrencies _getCurrencies;

  CurrenciesNotifier(this._getCurrencies) : super(const CurrenciesState());

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _getCurrencies();
      result.fold(
        (failure) => state = state.copyWith(isLoading: false, error: failure.message),
        (currencies) => state = state.copyWith(isLoading: false, currencies: currencies),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

/// Proveedor del notificador de monedas.
final currenciesNotifierProvider =
    StateNotifierProvider<CurrenciesNotifier, CurrenciesState>((ref) {
  final useCase = ref.watch(getCurrenciesProvider);
  return CurrenciesNotifier(useCase);
});

/// Estado de la tasa actual.
class CurrentRateState {
  final ExchangeRate? rate;
  final bool isLoading;
  final String? error;

  const CurrentRateState({
    this.rate,
    this.isLoading = false,
    this.error,
  });

  CurrentRateState copyWith({
    ExchangeRate? rate,
    bool? isLoading,
    String? error,
  }) {
    return CurrentRateState(
      rate: rate ?? this.rate,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notificador de la tasa actual.
class CurrentRateNotifier extends StateNotifier<CurrentRateState> {
  final GetCurrentRate _getCurrentRate;

  CurrentRateNotifier(this._getCurrentRate) : super(const CurrentRateState());

  Future<void> load(String fromCurrencyId, String toCurrencyId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _getCurrentRate(fromCurrencyId, toCurrencyId);
      result.fold(
        (failure) => state = state.copyWith(isLoading: false, error: failure.message),
        (rate) => state = state.copyWith(isLoading: false, rate: rate),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

/// Proveedor del notificador de tasa actual.
final currentRateNotifierProvider =
    StateNotifierProvider.family<CurrentRateNotifier, CurrentRateState, String>((ref, _) {
  final useCase = ref.watch(getCurrentRateProvider);
  return CurrentRateNotifier(useCase);
});

/// Estado del historial de tasas.
class RateHistoryState {
  final List<ExchangeRate> history;
  final bool isLoading;
  final String? error;

  const RateHistoryState({
    this.history = const [],
    this.isLoading = false,
    this.error,
  });

  RateHistoryState copyWith({
    List<ExchangeRate>? history,
    bool? isLoading,
    String? error,
  }) {
    return RateHistoryState(
      history: history ?? this.history,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notificador del historial de tasas.
class RateHistoryNotifier extends StateNotifier<RateHistoryState> {
  final GetRateHistory _getRateHistory;

  RateHistoryNotifier(this._getRateHistory) : super(const RateHistoryState());

  Future<void> load(String fromCurrencyId, String toCurrencyId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _getRateHistory(fromCurrencyId, toCurrencyId);
      result.fold(
        (failure) => state = state.copyWith(isLoading: false, error: failure.message),
        (history) => state = state.copyWith(isLoading: false, history: history),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

/// Proveedor del notificador de historial de tasas.
final rateHistoryNotifierProvider =
    StateNotifierProvider.family<RateHistoryNotifier, RateHistoryState, String>((ref, _) {
  final useCase = ref.watch(getRateHistoryProvider);
  return RateHistoryNotifier(useCase);
});