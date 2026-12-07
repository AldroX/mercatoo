/// DTO de alerta de ganancia para la capa de datos.
import 'package:decimal/decimal.dart';

class ProfitAlertDto {
  final String id;
  final String productId;
  final String productName;
  final String? comboId;
  final String? comboName;
  final String currentMarginPct;
  final String minMarginPct;
  final String shortfallPct;
  final String detectedAt; // ISO8601
  final String isActive;
  final String? resolvedAt;

  const ProfitAlertDto({
    required this.id,
    required this.productId,
    required this.productName,
    this.comboId,
    this.comboName,
    required this.currentMarginPct,
    required this.minMarginPct,
    required this.shortfallPct,
    required this.detectedAt,
    required this.isActive,
    this.resolvedAt,
  });

  factory ProfitAlertDto.fromMap(Map<String, dynamic> map) => ProfitAlertDto(
    id: map['id'] as String,
    productId: map['product_id'] as String,
    productName: map['product_name'] as String,
    comboId: map['combo_id'] as String?,
    comboName: map['combo_name'] as String?,
    currentMarginPct: map['current_margin_pct'] as String,
    minMarginPct: map['min_margin_pct'] as String,
    shortfallPct: map['shortfall_pct'] as String,
    detectedAt: map['detected_at'] as String,
    isActive: map['is_active'] as String,
    resolvedAt: map['resolved_at'] as String?,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'product_id': productId,
    'product_name': productName,
    'combo_id': comboId,
    'combo_name': comboName,
    'current_margin_pct': currentMarginPct,
    'min_margin_pct': minMarginPct,
    'shortfall_pct': shortfallPct,
    'detected_at': detectedAt,
    'is_active': isActive,
    'resolved_at': resolvedAt,
  };
}
