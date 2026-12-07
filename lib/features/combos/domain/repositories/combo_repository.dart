/// Contrato de repositorio de combos.

library;

import 'package:decimal/decimal.dart';

import 'package:mercatto/features/combos/domain/entities/combo.dart';
import 'package:mercatto/features/combos/domain/entities/combo_cost_snapshot.dart';
import 'package:mercatto/features/combos/domain/entities/combo_item.dart';

abstract class ComboRepository {
  Future<List<Combo>> getAllCombos();
  Future<Combo?> getComboById(String id);
  Future<String> createCombo(Combo combo);
  Future<void> updateCombo(Combo combo);
  Future<void> deleteCombo(String id);
  Future<List<ComboItem>> getComboItems(String comboId);
  Future<String> addComboItem(ComboItem item);
  Future<void> updateComboItem(ComboItem item);
  Future<void> deleteComboItem(String id);
  Future<ComboCalculationResult> calculateComboTotals(String comboId);

  // Costos con tasas del día
  Future<String> saveComboCostSnapshot(ComboCostSnapshot snapshot);
  Future<List<ComboCostSnapshot>> getComboCostSnapshots(String comboId);
  Future<ComboCostSnapshot?> getLatestComboCostSnapshot(String comboId);
  Future<ComboCostSnapshot> calculateComboCostWithExchangeRate(String comboId, String exchangeRateId);
}

/// Resultado del cálculo de totales de un combo.
class ComboCalculationResult {
  final Combo combo;
  final List<ComboItem> items;
  final Decimal totalCost;
  final Decimal totalSellPrice;
  final Decimal totalProfit;
  final Decimal overallProfitMarginPct;

  const ComboCalculationResult({
    required this.combo,
    required this.items,
    required this.totalCost,
    required this.totalSellPrice,
    required this.totalProfit,
    required this.overallProfitMarginPct,
  });
}
