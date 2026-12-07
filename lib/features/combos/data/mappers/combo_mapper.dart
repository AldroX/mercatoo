/// Mapper entre ComboDto y Combo.

library;

import 'package:decimal/decimal.dart';

import 'package:mercatto/features/combos/data/dto/combo_dto.dart';
import 'package:mercatto/features/combos/domain/entities/combo.dart';

class ComboMapper {
  static Combo toDomain(ComboDto dto) => Combo(
    id: dto.id,
    name: dto.name,
    description: dto.description,
    defaultProfitMarginPct: Decimal.parse(dto.defaultProfitMarginPct),
    isActive: dto.isActive == '1',
    createdAt: DateTime.parse(dto.createdAt),
    updatedAt: dto.updatedAt != null ? DateTime.parse(dto.updatedAt!) : null,
  );

  static ComboDto toDto(Combo domain) => ComboDto(
    id: domain.id,
    name: domain.name,
    description: domain.description,
    defaultProfitMarginPct: domain.defaultProfitMarginPct.toString(),
    isActive: domain.isActive ? '1' : '0',
    createdAt: domain.createdAt.toIso8601String(),
    updatedAt: domain.updatedAt?.toIso8601String(),
  );
}
