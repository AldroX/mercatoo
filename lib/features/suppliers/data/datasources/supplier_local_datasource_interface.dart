library;

import 'package:mercatto/features/suppliers/data/dto/supplier_dto.dart';

/// Contrato del datasource local de proveedores.
abstract class SupplierLocalDatasourceInterface {
  /// Obtiene todos los proveedores.
  Future<List<SupplierDto>> getAllSuppliers();

  /// Obtiene un proveedor por su id.
  Future<SupplierDto?> getSupplierById(String id);

  /// Crea un proveedor y devuelve su id.
  Future<String> createSupplier(SupplierDto supplier);

  /// Actualiza un proveedor existente.
  Future<void> updateSupplier(SupplierDto supplier);

  /// Elimina un proveedor por su id.
  Future<void> deleteSupplier(String id);
}
