/// Mapper entre ProfitAlertDto y ProfitAlert.

library;

import 'package:decimal/decimal.dart';

import 'package:mercatto/features/profit_alerts/data/dto/profit_alert_dto.dart';
import 'package:mercatto/features/profit_alerts/domain/entities/profit_alert.dart';

class ProfitAlertMapper {
  static ProfitAlert toDomain(ProfitAlertDto dto) => ProfitAlert(
    id: dto.id,
    productId: dto.productId,
    productName: dto.productName,
    comboId: dto.comboId,
    comboName: dto.comboName,
    currentMarginPct: Decimal.parse(dto.currentMarginPct),
    minMarginPct: Decimal.parse(dto.minMarginPct),
    shortfallPct: Decimal.parse(dto.shortfallPct),
    detectedAt: DateTime.parse(dto.detectedAt),
    isResolved: dto.isActive == '1',
    resolvedAt: dto.resolvedAt != null ? DateTime.parse(dto.resolvedAt!) : null,
  );

  static ProfitAlertDto toDto(ProfitAlert domain) => ProfitAlertDto(
    id: domain.id,
    productId: domain.productId,
    productName: domain.productName,
    comboId: domain.comboId,
    comboName: domain.comboName,
    currentMarginPct: domain.currentMarginPct.toString(),
    minMarginPct: domain.minMarginPct.toString(),
    shortfallPct: domain.shortfallPct.toString(),
    detectedAt: domain.detectedAt.toIso8601String(),
    isActive: domain.isResolved ? '1' : '0',
    resolvedAt: domain.resolvedAt?.toIso8601String(),
  );
}
