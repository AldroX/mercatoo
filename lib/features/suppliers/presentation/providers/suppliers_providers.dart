library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mercatto/features/suppliers/data/datasources/supplier_local_datasource_interface.dart';
import 'package:mercatto/features/suppliers/domain/entities/supplier.dart';
import 'package:mercatto/features/suppliers/domain/repositories/supplier_repository.dart';
import 'package:mercatto/features/suppliers/domain/usecases/usecases.dart';

/// Proveedor del datasource local de proveedores.
final supplierLocalDatasourceProvider =
    Provider<SupplierLocalDatasourceInterface>((ref) {
  throw UnimplementedError(
    'supplierLocalDatasourceProvider debe sobrescribirse en el bootstrap '
    'con una instancia real de SupplierLocalDatasource.',
  );
});

/// Proveedor del repositorio de proveedores.
final supplierRepositoryProvider = Provider<SupplierRepository>((ref) {
  throw UnimplementedError(
    'supplierRepositoryProvider debe sobrescribirse en el bootstrap '
    'con una instancia real de SupplierRepositoryImpl.',
  );
});

/// Proveedor del caso de uso GetSuppliers.
final getSuppliersProvider = Provider<GetSuppliers>((ref) {
  final repo = ref.watch(supplierRepositoryProvider);
  return GetSuppliers(repo);
});

/// Proveedor del caso de uso GetSupplierById.
final getSupplierByIdProvider = Provider<GetSupplierById>((ref) {
  final repo = ref.watch(supplierRepositoryProvider);
  return GetSupplierById(repo);
});

/// Proveedor del caso de uso CreateSupplier.
final createSupplierProvider = Provider<CreateSupplier>((ref) {
  final repo = ref.watch(supplierRepositoryProvider);
  return CreateSupplier(repo);
});

/// Proveedor del caso de uso UpdateSupplier.
final updateSupplierProvider = Provider<UpdateSupplier>((ref) {
  final repo = ref.watch(supplierRepositoryProvider);
  return UpdateSupplier(repo);
});

/// Proveedor del caso de uso DeleteSupplier.
final deleteSupplierProvider = Provider<DeleteSupplier>((ref) {
  final repo = ref.watch(supplierRepositoryProvider);
  return DeleteSupplier(repo);
});

/// Estado de la lista de proveedores.
class SuppliersState {
  final List<Supplier> suppliers;
  final bool isLoading;
  final String? error;

  const SuppliersState({
    this.suppliers = const [],
    this.isLoading = false,
    this.error,
  });

  SuppliersState copyWith({
    List<Supplier>? suppliers,
    bool? isLoading,
    String? error,
  }) {
    return SuppliersState(
      suppliers: suppliers ?? this.suppliers,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notificador de proveedores.
class SuppliersNotifier extends StateNotifier<SuppliersState> {
  final GetSuppliers _getSuppliers;
  final CreateSupplier _createSupplier;
  final UpdateSupplier _updateSupplier;
  final DeleteSupplier _deleteSupplier;

  SuppliersNotifier(
    this._getSuppliers,
    this._createSupplier,
    this._updateSupplier,
    this._deleteSupplier,
  ) : super(const SuppliersState());

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _getSuppliers();
      result.fold(
        (failure) => state = state.copyWith(isLoading: false, error: failure.message),
        (suppliers) => state = state.copyWith(isLoading: false, suppliers: suppliers),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> create(Supplier supplier) async {
    try {
      final result = await _createSupplier(supplier);
      return result.fold(
        (failure) {
          state = state.copyWith(error: failure.message);
          return false;
        },
        (_) {
          load();
          return true;
        },
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> update(Supplier supplier) async {
    try {
      final result = await _updateSupplier(supplier);
      return result.fold(
        (failure) {
          state = state.copyWith(error: failure.message);
          return false;
        },
        (_) {
          load();
          return true;
        },
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> delete(String id) async {
    try {
      final result = await _deleteSupplier(id);
      return result.fold(
        (failure) {
          state = state.copyWith(error: failure.message);
          return false;
        },
        (_) {
          load();
          return true;
        },
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }
}

/// Proveedor del notificador de proveedores.
final suppliersNotifierProvider =
    StateNotifierProvider<SuppliersNotifier, SuppliersState>((ref) {
  return SuppliersNotifier(
    ref.read(getSuppliersProvider),
    ref.read(createSupplierProvider),
    ref.read(updateSupplierProvider),
    ref.read(deleteSupplierProvider),
  );
});

/// Proveedor para obtener un proveedor por id (FutureProvider family).
final supplierByIdProvider =
    FutureProvider.family<Supplier?, String>((ref, id) async {
  final useCase = ref.read(getSupplierByIdProvider);
  final result = await useCase(id);
  return result.fold(
    (failure) => null,
    (supplier) => supplier,
  );
});
