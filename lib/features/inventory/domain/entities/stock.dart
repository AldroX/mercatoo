/// Stock de producto con cantidad y unidad.

library;

import 'package:decimal/decimal.dart';

class Stock {
  final String id;
  final String productId;
  final Decimal quantity;
  final String unit;
  final DateTime lastUpdated;

  const Stock({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.unit,
    required this.lastUpdated,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Stock && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
