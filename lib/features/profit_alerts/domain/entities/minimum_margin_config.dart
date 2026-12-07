/// Configuración de margen mínimo de ganancia por producto o global.

library;

import 'package:decimal/decimal.dart';

class MinimumMarginConfig {
  final String id;
  final String? productId; // null = configuración global para todos los productos
  final Decimal minMarginPct;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const MinimumMarginConfig({
    required this.id,
    this.productId,
    required this.minMarginPct,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MinimumMarginConfig && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
