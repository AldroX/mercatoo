/// Implementación del repositorio de inventario.

library;

import 'package:decimal/decimal.dart';

import 'package:mercatto/features/inventory/data/datasources/stock_local_datasource_interface.dart';
import 'package:mercatto/features/inventory/data/mappers/stock_mapper.dart';
import 'package:mercatto/features/inventory/data/mappers/stock_movement_mapper.dart';
import 'package:mercatto/features/inventory/domain/entities/stock.dart';
import 'package:mercatto/features/inventory/domain/entities/stock_movement.dart';
import 'package:mercatto/features/inventory/domain/repositories/stock_repository.dart';

class StockRepositoryImpl implements StockRepository {
  final StockLocalDatasourceInterface _datasource;

  StockRepositoryImpl(this._datasource);

  @override
  Future<List<Stock>> getAllStock() async {
    final dtos = await _datasource.getAllStock();
    return dtos.map(StockMapper.toDomain).toList();
  }

  @override
  Future<Stock?> getStockByProduct(String productId) async {
    final dto = await _datasource.getStockByProduct(productId);
    if (dto == null) return null;
    return StockMapper.toDomain(dto);
  }

  @override
  Future<List<StockMovement>> getAllMovements() async {
    final dtos = await _datasource.getAllMovements();
    return dtos.map(StockMovementMapper.toDomain).toList();
  }

  @override
  Future<List<StockMovement>> getMovementsByProduct(String productId) async {
    final dtos = await _datasource.getMovementsByProduct(productId);
    return dtos.map(StockMovementMapper.toDomain).toList();
  }

  @override
  Future<String> registerStock(Stock stock) async {
    final dto = StockMapper.toDto(stock);
    return await _datasource.insertStock(dto);
  }

  @override
  Future<void> updateStock(Stock stock) async {
    final dto = StockMapper.toDto(stock);
    await _datasource.updateStock(dto);
  }

  @override
  Future<String> registerMovement(StockMovement movement) async {
    final dto = StockMovementMapper.toDto(movement);
    return await _datasource.insertMovement(dto);
  }

  @override
  Future<Stock> adjustStock(String productId, Decimal newQuantity, String reason, String? referenceId) async {
    final dto = await _datasource.adjustStock(productId, newQuantity, reason, referenceId);
    return StockMapper.toDomain(dto);
  }

  @override
  Future<StockMovementResult> getMovementsByDateRange(DateTime start, DateTime end) async {
    final dtos = await _datasource.getMovementsByDateRange(start, end);
    final movements = dtos.map(StockMovementMapper.toDomain).toList();

    Decimal totalEntries = Decimal.zero;
    Decimal totalExits = Decimal.zero;

    for (final m in movements) {
      if (m.type == MovementType.entry) {
        totalEntries = totalEntries + m.quantity;
      } else if (m.type == MovementType.exit) {
        totalExits = totalExits + m.quantity;
      }
    }

    return StockMovementResult(
      movements: movements,
      totalEntries: totalEntries,
      totalExits: totalExits,
      netChange: totalEntries - totalExits,
    );
  }
}
