/// Mapper entre ComboCostSnapshotDto y ComboCostSnapshot.

library;

import 'package:decimal/decimal.dart';

import 'package:mercatto/features/combos/data/dto/combo_cost_snapshot_dto.dart';
import 'package:mercatto/features/combos/domain/entities/combo_cost_snapshot.dart';

class ComboCostSnapshotMapper {
  static ComboCostSnapshot toDomain(ComboCostSnapshotDto dto) => ComboCostSnapshot(
    id: dto.id,
    comboId: dto.comboId,
    exchangeRateId: dto.exchangeRateId,
    calculatedAt: DateTime.parse(dto.calculatedAt),
    totalCostInBaseCurrency: Decimal.parse(dto.totalCostInBaseCurrency),
    totalSellPriceInBaseCurrency: Decimal.parse(dto.totalSellPriceInBaseCurrency),
    totalProfitInBaseCurrency: Decimal.parse(dto.totalProfitInBaseCurrency),
    overallProfitMarginPct: Decimal.parse(dto.overallProfitMarginPct),
    items: [], // Los ítems se cargan por separado
  );

  static ComboCostSnapshotDto toDto(ComboCostSnapshot domain) => ComboCostSnapshotDto(
    id: domain.id,
    comboId: domain.comboId,
    exchangeRateId: domain.exchangeRateId,
    calculatedAt: domain.calculatedAt.toIso8601String(),
    totalCostInBaseCurrency: domain.totalCostInBaseCurrency.toString(),
    totalSellPriceInBaseCurrency: domain.totalSellPriceInBaseCurrency.toString(),
    totalProfitInBaseCurrency: domain.totalProfitInBaseCurrency.toString(),
    overallProfitMarginPct: domain.overallProfitMarginPct.toString(),
  );
}

/// Mapper entre ComboItemCostSnapshotDto y ComboItemCostSnapshot.
class ComboItemCostSnapshotMapper {
  static ComboItemCostSnapshot toDomain(ComboItemCostSnapshotDto dto) => ComboItemCostSnapshot(
    id: dto.id,
    productId: dto.productId,
    quantity: Decimal.parse(dto.quantity),
    costPriceInBaseCurrency: Decimal.parse(dto.costPriceInBaseCurrency),
    totalCostInBaseCurrency: Decimal.parse(dto.totalCostInBaseCurrency),
    profitMarginPct: dto.profitMarginPct != null ? Decimal.parse(dto.profitMarginPct!) : null,
    sellPriceInBaseCurrency: Decimal.parse(dto.sellPriceInBaseCurrency),
    profitInBaseCurrency: Decimal.parse(dto.profitInBaseCurrency),
  );

  static ComboItemCostSnapshotDto toDto(ComboItemCostSnapshot domain) => ComboItemCostSnapshotDto(
    id: domain.id,
    comboCostSnapshotId: '', // Se asigna al insertar
    productId: domain.productId,
    quantity: domain.quantity.toString(),
    costPriceInBaseCurrency: domain.costPriceInBaseCurrency.toString(),
    totalCostInBaseCurrency: domain.totalCostInBaseCurrency.toString(),
    profitMarginPct: domain.profitMarginPct?.toString(),
    sellPriceInBaseCurrency: domain.sellPriceInBaseCurrency.toString(),
    profitInBaseCurrency: domain.profitInBaseCurrency.toString(),
  );
}
