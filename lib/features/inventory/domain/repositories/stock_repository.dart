/// Contrato de repositorio de inventario.

library;

import 'package:decimal/decimal.dart';

import 'package:mercatto/features/inventory/domain/entities/stock.dart';
import 'package:mercatto/features/inventory/domain/entities/stock_movement.dart';

abstract class StockRepository {
  Future<List<Stock>> getAllStock();
  Future<Stock?> getStockByProduct(String productId);
  Future<List<StockMovement>> getAllMovements();
  Future<List<StockMovement>> getMovementsByProduct(String productId);
  Future<String> registerStock(Stock stock);
  Future<void> updateStock(Stock stock);
  Future<String> registerMovement(StockMovement movement);
  Future<Stock> adjustStock(String productId, Decimal newQuantity, String reason, String? referenceId);
  Future<StockMovementResult> getMovementsByDateRange(DateTime start, DateTime end);
}

/// Resultado de movimientos por rango de fechas.
class StockMovementResult {
  final List<StockMovement> movements;
  final Decimal totalEntries;
  final Decimal totalExits;
  final Decimal netChange;

  const StockMovementResult({
    required this.movements,
    required this.totalEntries,
    required this.totalExits,
    required this.netChange,
  });
}
