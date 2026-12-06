library;

import 'package:mercatto/features/suppliers/data/dto/supplier_dto.dart';
import 'package:mercatto/features/suppliers/data/datasources/supplier_local_datasource_interface.dart';

/// Implementación en memoria del datasource local de proveedores.
class SupplierLocalDatasource implements SupplierLocalDatasourceInterface {
  final List<SupplierDto> _suppliers = [];

  @override
  Future<List<SupplierDto>> getAllSuppliers() async {
    return List.unmodifiable(_suppliers);
  }

  @override
  Future<SupplierDto?> getSupplierById(String id) async {
    try {
      return _suppliers.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<String> createSupplier(SupplierDto supplier) async {
    _suppliers.add(supplier);
    return supplier.id;
  }

  @override
  Future<void> updateSupplier(SupplierDto supplier) async {
    final index = _suppliers.indexWhere((s) => s.id == supplier.id);
    if (index == -1) {
      throw Exception('Proveedor no encontrado: ${supplier.id}');
    }
    _suppliers[index] = supplier;
  }

  @override
  Future<void> deleteSupplier(String id) async {
    _suppliers.removeWhere((s) => s.id == id);
  }
}
