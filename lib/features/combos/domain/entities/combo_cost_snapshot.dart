/// Costo calculado de un combo con las tasas del día de compra.

library;

import 'package:decimal/decimal.dart';

class ComboCostSnapshot {
  final String id;
  final String comboId;
  final String exchangeRateId;
  final DateTime calculatedAt;
  final Decimal totalCostInBaseCurrency; // Costo en moneda base (CUP) con tasas del día
  final Decimal totalSellPriceInBaseCurrency;
  final Decimal totalProfitInBaseCurrency;
  final Decimal overallProfitMarginPct;
  final List<ComboItemCostSnapshot> items;

  const ComboCostSnapshot({
    required this.id,
    required this.comboId,
    required this.exchangeRateId,
    required this.calculatedAt,
    required this.totalCostInBaseCurrency,
    required this.totalSellPriceInBaseCurrency,
    required this.totalProfitInBaseCurrency,
    required this.overallProfitMarginPct,
    required this.items,
  });

  ComboCostSnapshot copyWith({
    String? id,
    String? comboId,
    String? exchangeRateId,
    DateTime? calculatedAt,
    Decimal? totalCostInBaseCurrency,
    Decimal? totalSellPriceInBaseCurrency,
    Decimal? totalProfitInBaseCurrency,
    Decimal? overallProfitMarginPct,
    List<ComboItemCostSnapshot>? items,
  }) {
    return ComboCostSnapshot(
      id: id ?? this.id,
      comboId: comboId ?? this.comboId,
      exchangeRateId: exchangeRateId ?? this.exchangeRateId,
      calculatedAt: calculatedAt ?? this.calculatedAt,
      totalCostInBaseCurrency: totalCostInBaseCurrency ?? this.totalCostInBaseCurrency,
      totalSellPriceInBaseCurrency: totalSellPriceInBaseCurrency ?? this.totalSellPriceInBaseCurrency,
      totalProfitInBaseCurrency: totalProfitInBaseCurrency ?? this.totalProfitInBaseCurrency,
      overallProfitMarginPct: overallProfitMarginPct ?? this.overallProfitMarginPct,
      items: items ?? this.items,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ComboCostSnapshot && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Costo de un ítem de combo con tasas del día.
class ComboItemCostSnapshot {
  final String id;
  final String productId;
  final Decimal quantity;
  final Decimal costPriceInBaseCurrency; // Costo en moneda base con tasa del día
  final Decimal totalCostInBaseCurrency; // costo * quantity
  final Decimal? profitMarginPct;
  final Decimal sellPriceInBaseCurrency; // Precio de venta calculado con tasa del día
  final Decimal profitInBaseCurrency;

  const ComboItemCostSnapshot({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.costPriceInBaseCurrency,
    required this.totalCostInBaseCurrency,
    this.profitMarginPct,
    required this.sellPriceInBaseCurrency,
    required this.profitInBaseCurrency,
  });
}
