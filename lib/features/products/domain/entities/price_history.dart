/// Historial de precios de compra de un producto por comercio.
library;
import 'package:decimal/decimal.dart';

class PriceHistory {
  final String id;
  final String productId;
  final String commerceName;
  final Decimal purchasePrice;
  final DateTime date;
  final bool isCurrent;

  const PriceHistory({
    required this.id,
    required this.productId,
    required this.commerceName,
    required this.purchasePrice,
    required this.date,
    this.isCurrent = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PriceHistory && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
