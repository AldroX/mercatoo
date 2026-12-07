/// Implementación en memoria del datasource de combos.

library;

import 'package:mercatto/features/combos/data/dto/combo_cost_snapshot_dto.dart';
import 'package:mercatto/features/combos/data/dto/combo_dto.dart';
import 'package:mercatto/features/combos/data/dto/combo_item_dto.dart';
import 'package:mercatto/features/combos/data/datasources/combo_local_datasource_interface.dart';

class ComboLocalDatasource implements ComboLocalDatasourceInterface {
  final List<ComboDto> _combos = [];
  final List<ComboItemDto> _items = [];
  final List<ComboCostSnapshotDto> _costSnapshots = [];
  final List<ComboItemCostSnapshotDto> _itemCostSnapshots = [];

  @override
  Future<List<ComboDto>> getAllCombos() async {
    return _combos.toList();
  }

  @override
  Future<ComboDto?> getComboById(String id) async {
    final found = _combos.where((c) => c.id == id);
    return found.isNotEmpty ? found.first : null;
  }

  @override
  Future<String> insertCombo(ComboDto combo) async {
    _combos.add(combo);
    return combo.id;
  }

  @override
  Future<void> updateCombo(ComboDto combo) async {
    final index = _combos.indexWhere((c) => c.id == combo.id);
    if (index != -1) {
      _combos[index] = combo;
    }
  }

  @override
  Future<void> deleteCombo(String id) async {
    _combos.removeWhere((c) => c.id == id);
    _items.removeWhere((i) => i.comboId == id);
    _costSnapshots.removeWhere((s) => s.comboId == id);
    _itemCostSnapshots.removeWhere((i) => _costSnapshots.any((s) => s.id == i.comboCostSnapshotId && s.comboId == id));
  }

  @override
  Future<List<ComboItemDto>> getComboItems(String comboId) async {
    return _items.where((i) => i.comboId == comboId).toList();
  }

  @override
  Future<String> insertComboItem(ComboItemDto item) async {
    _items.add(item);
    return item.id;
  }

  @override
  Future<void> updateComboItem(ComboItemDto item) async {
    final index = _items.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      _items[index] = item;
    }
  }

  @override
  Future<void> deleteComboItem(String id) async {
    _items.removeWhere((i) => i.id == id);
  }

  // --- Costos con tasas del día ---

  @override
  Future<String> insertComboCostSnapshot(ComboCostSnapshotDto snapshot) async {
    _costSnapshots.add(snapshot);
    return snapshot.id;
  }

  @override
  Future<List<ComboCostSnapshotDto>> getComboCostSnapshots(String comboId) async {
    return _costSnapshots.where((s) => s.comboId == comboId).toList()
      ..sort((a, b) => b.calculatedAt.compareTo(a.calculatedAt));
  }

  @override
  Future<ComboCostSnapshotDto?> getLatestComboCostSnapshot(String comboId) async {
    final found = _costSnapshots.where((s) => s.comboId == comboId);
    return found.isNotEmpty ? found.first : null;
  }

  @override
  Future<List<ComboItemCostSnapshotDto>> getComboItemCostSnapshots(String comboCostSnapshotId) async {
    return _itemCostSnapshots.where((i) => i.comboCostSnapshotId == comboCostSnapshotId).toList();
  }

  @override
  Future<String> insertComboItemCostSnapshot(ComboItemCostSnapshotDto item) async {
    _itemCostSnapshots.add(item);
    return item.id;
  }
}
