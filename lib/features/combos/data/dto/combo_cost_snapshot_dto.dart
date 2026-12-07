/// DTO de ComboCostSnapshot para la capa de datos.
import 'package:decimal/decimal.dart';

class ComboCostSnapshotDto {
  final String id;
  final String comboId;
  final String exchangeRateId;
  final String calculatedAt; // ISO8601
  final String totalCostInBaseCurrency;
  final String totalSellPriceInBaseCurrency;
  final String totalProfitInBaseCurrency;
  final String overallProfitMarginPct;

  const ComboCostSnapshotDto({
    required this.id,
    required this.comboId,
    required this.exchangeRateId,
    required this.calculatedAt,
    required this.totalCostInBaseCurrency,
    required this.totalSellPriceInBaseCurrency,
    required this.totalProfitInBaseCurrency,
    required this.overallProfitMarginPct,
  });

  factory ComboCostSnapshotDto.fromMap(Map<String, dynamic> map) =>
      ComboCostSnapshotDto(
        id: map['id'] as String,
        comboId: map['combo_id'] as String,
        exchangeRateId: map['exchange_rate_id'] as String,
        calculatedAt: map['calculated_at'] as String,
        totalCostInBaseCurrency: map['total_cost_in_base_currency'] as String,
        totalSellPriceInBaseCurrency: map['total_sell_price_in_base_currency'] as String,
        totalProfitInBaseCurrency: map['total_profit_in_base_currency'] as String,
        overallProfitMarginPct: map['overall_profit_margin_pct'] as String,
      );

  Map<String, dynamic> toMap() => {
    'id': id,
    'combo_id': comboId,
    'exchange_rate_id': exchangeRateId,
    'calculated_at': calculatedAt,
    'total_cost_in_base_currency': totalCostInBaseCurrency,
    'total_sell_price_in_base_currency': totalSellPriceInBaseCurrency,
    'total_profit_in_base_currency': totalProfitInBaseCurrency,
    'overall_profit_margin_pct': overallProfitMarginPct,
  };
}

/// DTO de ComboItemCostSnapshot para la capa de datos.
class ComboItemCostSnapshotDto {
  final String id;
  final String comboCostSnapshotId;
  final String productId;
  final String quantity;
  final String costPriceInBaseCurrency;
  final String totalCostInBaseCurrency;
  final String? profitMarginPct;
  final String sellPriceInBaseCurrency;
  final String profitInBaseCurrency;

  const ComboItemCostSnapshotDto({
    required this.id,
    required this.comboCostSnapshotId,
    required this.productId,
    required this.quantity,
    required this.costPriceInBaseCurrency,
    required this.totalCostInBaseCurrency,
    this.profitMarginPct,
    required this.sellPriceInBaseCurrency,
    required this.profitInBaseCurrency,
  });

  factory ComboItemCostSnapshotDto.fromMap(Map<String, dynamic> map) =>
      ComboItemCostSnapshotDto(
        id: map['id'] as String,
        comboCostSnapshotId: map['combo_cost_snapshot_id'] as String,
        productId: map['product_id'] as String,
        quantity: map['quantity'] as String,
        costPriceInBaseCurrency: map['cost_price_in_base_currency'] as String,
        totalCostInBaseCurrency: map['total_cost_in_base_currency'] as String,
        profitMarginPct: map['profit_margin_pct'] as String?,
        sellPriceInBaseCurrency: map['sell_price_in_base_currency'] as String,
        profitInBaseCurrency: map['profit_in_base_currency'] as String,
      );

  Map<String, dynamic> toMap() => {
    'id': id,
    'combo_cost_snapshot_id': comboCostSnapshotId,
    'product_id': productId,
    'quantity': quantity,
    'cost_price_in_base_currency': costPriceInBaseCurrency,
    'total_cost_in_base_currency': totalCostInBaseCurrency,
    'profit_margin_pct': profitMarginPct,
    'sell_price_in_base_currency': sellPriceInBaseCurrency,
    'profit_in_base_currency': profitInBaseCurrency,
  };
}
