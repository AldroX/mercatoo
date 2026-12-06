library;

import 'package:mercatto/features/suppliers/data/datasources/supplier_local_datasource_interface.dart';
import 'package:mercatto/features/suppliers/data/mappers/supplier_mapper.dart';
import 'package:mercatto/features/suppliers/domain/entities/supplier.dart';
import 'package:mercatto/features/suppliers/domain/repositories/supplier_repository.dart';

class SupplierRepositoryImpl implements SupplierRepository {
  final SupplierLocalDatasourceInterface _datasource;

  SupplierRepositoryImpl(this._datasource);

  @override
  Future<List<Supplier>> getAllSuppliers() async {
    final dtos = await _datasource.getAllSuppliers();
    return dtos.map(SupplierMapper.toDomain).toList();
  }

  @override
  Future<Supplier?> getSupplierById(String id) async {
    final dto = await _datasource.getSupplierById(id);
    if (dto == null) return null;
    return SupplierMapper.toDomain(dto);
  }

  @override
  Future<String> createSupplier(Supplier supplier) async {
    final dto = SupplierMapper.toDto(supplier);
    return await _datasource.createSupplier(dto);
  }

  @override
  Future<void> updateSupplier(Supplier supplier) async {
    final dto = SupplierMapper.toDto(supplier);
    await _datasource.updateSupplier(dto);
  }

  @override
  Future<void> deleteSupplier(String id) async {
    await _datasource.deleteSupplier(id);
  }
}
