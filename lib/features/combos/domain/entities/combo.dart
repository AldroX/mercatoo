/// Combo de productos con ganancia configurada por producto.

library;

import 'package:decimal/decimal.dart';

class Combo {
  final String id;
  final String name;
  final String? description;
  final Decimal defaultProfitMarginPct;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? exchangeRateId; // Tasa del día aplicada al crear el combo

  Combo({
    required this.id,
    required this.name,
    this.description,
    required this.defaultProfitMarginPct,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
    this.exchangeRateId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Combo && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
