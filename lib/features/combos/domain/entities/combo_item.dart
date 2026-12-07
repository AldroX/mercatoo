/// Ítem de un combo con ganancia configurada por producto.

library;

import 'package:decimal/decimal.dart';

class ComboItem {
  final String id;
  final String comboId;
  final String productId;
  final Decimal quantity;
  final Decimal costPrice;
  final Decimal? profitMarginPct;
  final Decimal? sellPrice;
  final bool isActive;

  ComboItem({
    required this.id,
    required this.comboId,
    required this.productId,
    required this.quantity,
    required this.costPrice,
    this.profitMarginPct,
    this.sellPrice,
    this.isActive = true,
  });

  /// Calcula el precio de venta basado en la ganancia configurada
  /// o la ganancia por defecto del combo.
  Decimal calculateSellPrice(Decimal defaultMarginPct) {
    final margin = profitMarginPct ?? defaultMarginPct;
    if (margin == Decimal.zero) {
      return costPrice;
    }
    final marginDouble = double.parse(margin.toString());
    final multiplier = 1 + marginDouble / 100;
    final costPriceDouble = double.parse(costPrice.toString());
    return Decimal.parse((costPriceDouble * multiplier).toString());
  }

  /// Calcula el aporte de ganancia de este ítem.
  Decimal calculateProfit(Decimal defaultMarginPct) {
    final sellPrice = calculateSellPrice(defaultMarginPct);
    final profitPerUnitDouble = double.parse(sellPrice.toString()) - double.parse(costPrice.toString());
    final quantityDouble = double.parse(quantity.toString());
    return Decimal.parse((profitPerUnitDouble * quantityDouble).toString());
  }

  /// Calcula el costo total de este ítem.
  Decimal calculateTotalCost() {
    return Decimal.parse((double.parse(costPrice.toString()) * double.parse(quantity.toString())).toString());
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ComboItem && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
