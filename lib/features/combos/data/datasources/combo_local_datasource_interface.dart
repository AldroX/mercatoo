/// Contrato del datasource local de combos.

library;

import 'package:decimal/decimal.dart';

import 'package:mercatto/features/combos/data/dto/combo_cost_snapshot_dto.dart';
import 'package:mercatto/features/combos/data/dto/combo_dto.dart';
import 'package:mercatto/features/combos/data/dto/combo_item_dto.dart';

abstract class ComboLocalDatasourceInterface {
  Future<List<ComboDto>> getAllCombos();
  Future<ComboDto?> getComboById(String id);
  Future<String> insertCombo(ComboDto combo);
  Future<void> updateCombo(ComboDto combo);
  Future<void> deleteCombo(String id);
  Future<List<ComboItemDto>> getComboItems(String comboId);
  Future<String> insertComboItem(ComboItemDto item);
  Future<void> updateComboItem(ComboItemDto item);
  Future<void> deleteComboItem(String id);

  // Costos con tasas del día
  Future<String> insertComboCostSnapshot(ComboCostSnapshotDto snapshot);
  Future<List<ComboCostSnapshotDto>> getComboCostSnapshots(String comboId);
  Future<ComboCostSnapshotDto?> getLatestComboCostSnapshot(String comboId);
  Future<List<ComboItemCostSnapshotDto>> getComboItemCostSnapshots(String comboCostSnapshotId);
  Future<String> insertComboItemCostSnapshot(ComboItemCostSnapshotDto item);
}
