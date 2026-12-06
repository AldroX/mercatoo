library;

import 'package:mercatto/core/errors/either.dart';
import '../repositories/supplier_repository.dart';
import '../entities/supplier.dart';

/// Obtiene la lista de todos los proveedores.
class GetSuppliers {
  final SupplierRepository repository;

  GetSuppliers(this.repository);

  Future<Either<Failure, List<Supplier>>> call() async {
    try {
      final suppliers = await repository.getAllSuppliers();
      return right(suppliers);
    } catch (e) {
      return left(DatabaseFailure(message: 'Error obteniendo proveedores: $e'));
    }
  }
}

/// Obtiene un proveedor por su id.
class GetSupplierById {
  final SupplierRepository repository;

  GetSupplierById(this.repository);

  Future<Either<Failure, Supplier>> call(String id) async {
    try {
      final supplier = await repository.getSupplierById(id);
      if (supplier == null) {
        return left(NotFoundFailure(message: 'Proveedor no encontrado: $id'));
      }
      return right(supplier);
    } catch (e) {
      return left(DatabaseFailure(message: 'Error obteniendo proveedor: $e'));
    }
  }
}

/// Crea un nuevo proveedor.
class CreateSupplier {
  final SupplierRepository repository;

  CreateSupplier(this.repository);

  Future<Either<Failure, String>> call(Supplier supplier) async {
    try {
      final id = await repository.createSupplier(supplier);
      return right(id);
    } catch (e) {
      return left(DatabaseFailure(message: 'Error creando proveedor: $e'));
    }
  }
}

/// Actualiza un proveedor existente.
class UpdateSupplier {
  final SupplierRepository repository;

  UpdateSupplier(this.repository);

  Future<Either<Failure, void>> call(Supplier supplier) async {
    try {
      await repository.updateSupplier(supplier);
      return right(null);
    } catch (e) {
      return left(DatabaseFailure(message: 'Error actualizando proveedor: $e'));
    }
  }
}

/// Elimina un proveedor por su id.
class DeleteSupplier {
  final SupplierRepository repository;

  DeleteSupplier(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    try {
      await repository.deleteSupplier(id);
      return right(null);
    } catch (e) {
      return left(DatabaseFailure(message: 'Error eliminando proveedor: $e'));
    }
  }
}
