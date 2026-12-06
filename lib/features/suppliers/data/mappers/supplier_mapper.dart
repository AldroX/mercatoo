library;

import 'package:mercatto/features/suppliers/data/dto/supplier_dto.dart';
import 'package:mercatto/features/suppliers/domain/entities/supplier.dart';

class SupplierMapper {
  /// Convierte un SupplierDto a Supplier (dominio).
  static Supplier toDomain(SupplierDto dto) => Supplier(
    id: dto.id,
    name: dto.name,
    contactName: dto.contactName,
    phone: dto.phone,
    email: dto.email,
    address: dto.address,
    notes: dto.notes,
    isActive: dto.isActive,
    createdAt: DateTime.parse(dto.createdAt),
  );

  /// Convierte un Supplier a SupplierDto (datos).
  static SupplierDto toDto(Supplier domain) => SupplierDto(
    id: domain.id,
    name: domain.name,
    contactName: domain.contactName,
    phone: domain.phone,
    email: domain.email,
    address: domain.address,
    notes: domain.notes,
    isActive: domain.isActive,
    createdAt: domain.createdAt.toIso8601String(),
  );
}
