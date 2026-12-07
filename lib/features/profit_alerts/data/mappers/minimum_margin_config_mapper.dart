/// Mapper entre MinimumMarginConfigDto y MinimumMarginConfig.

library;

import 'package:decimal/decimal.dart';

import 'package:mercatto/features/profit_alerts/data/dto/minimum_margin_config_dto.dart';
import 'package:mercatto/features/profit_alerts/domain/entities/minimum_margin_config.dart';

class MinimumMarginConfigMapper {
  static MinimumMarginConfig toDomain(MinimumMarginConfigDto dto) =>
      MinimumMarginConfig(
        id: dto.id,
        productId: dto.productId,
        minMarginPct: Decimal.parse(dto.minMarginPct),
        isActive: dto.isActive == '1',
        createdAt: DateTime.parse(dto.createdAt),
        updatedAt: dto.updatedAt != null ? DateTime.parse(dto.updatedAt!) : null,
      );

  static MinimumMarginConfigDto toDto(MinimumMarginConfig domain) =>
      MinimumMarginConfigDto(
        id: domain.id,
        productId: domain.productId,
        minMarginPct: domain.minMarginPct.toString(),
        isActive: domain.isActive ? '1' : '0',
        createdAt: domain.createdAt.toIso8601String(),
        updatedAt: domain.updatedAt?.toIso8601String(),
      );
}
