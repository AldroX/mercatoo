/// Alerta de margen de ganancia mínimo no cubierto.

library;

import 'package:decimal/decimal.dart';

class ProfitAlert {
  final String id;
  final String productId;
  final String productName;
  final String? comboId;
  final String? comboName;
  final Decimal currentMarginPct;
  final Decimal minMarginPct;
  final Decimal shortfallPct;
  final DateTime detectedAt;
  final bool isResolved;
  final DateTime? resolvedAt;

  const ProfitAlert({
    required this.id,
    required this.productId,
    required this.productName,
    this.comboId,
    this.comboName,
    required this.currentMarginPct,
    required this.minMarginPct,
    required this.shortfallPct,
    required this.detectedAt,
    this.isResolved = false,
    this.resolvedAt,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProfitAlert && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  /// Retorna true si el margen actual es menor al mínimo (alerta activa)
  bool get isBelowMinimum => currentMarginPct < minMarginPct;
}
