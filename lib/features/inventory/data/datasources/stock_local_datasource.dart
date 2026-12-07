/// Implementación en memoria del datasource de inventario.

library;

import 'package:decimal/decimal.dart';

import 'package:mercatto/features/inventory/data/dto/stock_dto.dart';
import 'package:mercatto/features/inventory/data/dto/stock_movement_dto.dart';
import 'package:mercatto/features/inventory/data/datasources/stock_local_datasource_interface.dart';

class StockLocalDatasource implements StockLocalDatasourceInterface {
  final List<StockDto> _stock = [];
  final List<StockMovementDto> _movements = [];

  @override
  Future<List<StockDto>> getAllStock() async {
    return _stock.toList();
  }

  @override
  Future<StockDto?> getStockByProduct(String productId) async {
    final found = _stock.where((s) => s.productId == productId);
    return found.isNotEmpty ? found.first : null;
  }

  @override
  Future<List<StockMovementDto>> getAllMovements() async {
    return _movements.toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Future<List<StockMovementDto>> getMovementsByProduct(String productId) async {
    return _movements
        .where((m) => m.productId == productId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Future<String> insertStock(StockDto stock) async {
    _stock.add(stock);
    return stock.id;
  }

  @override
  Future<void> updateStock(StockDto stock) async {
    final index = _stock.indexWhere((s) => s.id == stock.id);
    if (index != -1) {
      _stock[index] = stock;
    }
  }

  @override
  Future<String> insertMovement(StockMovementDto movement) async {
    _movements.add(movement);
    return movement.id;
  }

  @override
  Future<StockDto> adjustStock(String productId, Decimal newQuantity, String reason, String? referenceId) async {
    final existing = _stock.where((s) => s.productId == productId);
    final currentStock = existing.isNotEmpty ? existing.first : null;

    final now = DateTime.now();
    final movementId = 'mov-${now.millisecondsSinceEpoch}';

    final movementDto = StockMovementDto(
      id: movementId,
      productId: productId,
      type: 'adjustment',
      quantity: newQuantity.toString(),
      date: now.toIso8601String(),
      reference: reason,
      referenceId: referenceId,
      notes: 'Ajuste de inventario: $reason',
    );
    _movements.add(movementDto);

    final stockId = 'stock-${now.millisecondsSinceEpoch}';
    final stockDto = StockDto(
      id: stockId,
      productId: productId,
      quantity: newQuantity.toString(),
      unit: currentStock?.unit ?? 'und',
      lastUpdated: now.toIso8601String(),
    );

    final existingIndex = _stock.indexWhere((s) => s.productId == productId);
    if (existingIndex != -1) {
      _stock[existingIndex] = stockDto;
    } else {
      _stock.add(stockDto);
    }

    return stockDto;
  }

  @override
  Future<List<StockMovementDto>> getMovementsByDateRange(DateTime start, DateTime end) async {
    return _movements
        .where((m) {
          final d = DateTime.tryParse(m.date);
          return d != null && d.isAfter(start) && d.isBefore(end);
        })
        .toList()
      ..sort((a, b) => DateTime.parse(b.date).compareTo(DateTime.parse(a.date)));
  }
}
