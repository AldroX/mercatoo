library;

import '../entities/supplier.dart';

abstract class SupplierRepository {
  /// Obtiene todos los proveedores.
  Future<List<Supplier>> getAllSuppliers();

  /// Obtiene un proveedor por su id.
  Future<Supplier?> getSupplierById(String id);

  /// Crea un nuevo proveedor y devuelve su id.
  Future<String> createSupplier(Supplier supplier);

  /// Actualiza un proveedor existente.
  Future<void> updateSupplier(Supplier supplier);

  /// Elimina un proveedor por su id.
  Future<void> deleteSupplier(String id);
}
