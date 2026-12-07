/// Implementación del repositorio de combos.

library;

import 'package:decimal/decimal.dart';

import 'package:mercatto/features/combos/data/datasources/combo_local_datasource_interface.dart';
import 'package:mercatto/features/combos/data/mappers/combo_item_mapper.dart';
import 'package:mercatto/features/combos/data/mappers/combo_mapper.dart';
import 'package:mercatto/features/combos/domain/entities/combo.dart';
import 'package:mercatto/features/combos/domain/entities/combo_item.dart';
import 'package:mercatto/features/combos/domain/repositories/combo_repository.dart';

class ComboRepositoryImpl implements ComboRepository {
  final ComboLocalDatasourceInterface _datasource;

  ComboRepositoryImpl(this._datasource);

  @override
  Future<List<Combo>> getAllCombos() async {
    final dtos = await _datasource.getAllCombos();
    return dtos.map(ComboMapper.toDomain).toList();
  }

  @override
  Future<Combo?> getComboById(String id) async {
    final dto = await _datasource.getComboById(id);
    if (dto == null) return null;
    return ComboMapper.toDomain(dto);
  }

  @override
  Future<String> createCombo(Combo combo) async {
    final dto = ComboMapper.toDto(combo);
    return await _datasource.insertCombo(dto);
  }

  @override
  Future<void> updateCombo(Combo combo) async {
    final dto = ComboMapper.toDto(combo);
    await _datasource.updateCombo(dto);
  }

  @override
  Future<void> deleteCombo(String id) async {
    await _datasource.deleteCombo(id);
  }

  @override
  Future<List<ComboItem>> getComboItems(String comboId) async {
    final dtos = await _datasource.getComboItems(comboId);
    return dtos.map(ComboItemMapper.toDomain).toList();
  }

  @override
  Future<String> addComboItem(ComboItem item) async {
    final dto = ComboItemMapper.toDto(item);
    return await _datasource.insertComboItem(dto);
  }

  @override
  Future<void> updateComboItem(ComboItem item) async {
    final dto = ComboItemMapper.toDto(item);
    await _datasource.updateComboItem(dto);
  }

  @override
  Future<void> deleteComboItem(String id) async {
    await _datasource.deleteComboItem(id);
  }

  @override
  Future<ComboCalculationResult> calculateComboTotals(String comboId) async {
    final combo = await getComboById(comboId);
    if (combo == null) {
      throw Exception('Combo no encontrado: $comboId');
    }

    final items = await getComboItems(comboId);

    Decimal totalCost = Decimal.zero;
    Decimal totalSellPrice = Decimal.zero;
    Decimal totalProfit = Decimal.zero;

    for (final item in items) {
      totalCost = totalCost + item.calculateTotalCost();
      final sellPrice = item.calculateSellPrice(combo.defaultProfitMarginPct);
      totalSellPrice = totalSellPrice + sellPrice;
      final profit = item.calculateProfit(combo.defaultProfitMarginPct);
      totalProfit = totalProfit + profit;
    }

    final overallMargin = totalCost == Decimal.zero
        ? Decimal.zero
        : Decimal.parse(((double.parse(totalProfit.toString()) / double.parse(totalCost.toString()) * 100).toString()));

    return ComboCalculationResult(
      combo: combo,
      items: items,
      totalCost: totalCost,
      totalSellPrice: totalSellPrice,
      totalProfit: totalProfit,
      overallProfitMarginPct: overallMargin,
    );
  }
}
