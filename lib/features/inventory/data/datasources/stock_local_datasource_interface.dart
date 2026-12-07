/// Contrato del datasource local de inventario.

library;

import 'package:decimal/decimal.dart';

import 'package:mercatto/features/inventory/data/dto/stock_dto.dart';
import 'package:mercatto/features/inventory/data/dto/stock_movement_dto.dart';

abstract class StockLocalDatasourceInterface {
  Future<List<StockDto>> getAllStock();
  Future<StockDto?> getStockByProduct(String productId);
  Future<List<StockMovementDto>> getAllMovements();
  Future<List<StockMovementDto>> getMovementsByProduct(String productId);
  Future<String> insertStock(StockDto stock);
  Future<void> updateStock(StockDto stock);
  Future<String> insertMovement(StockMovementDto movement);
  Future<StockDto> adjustStock(String productId, Decimal newQuantity, String reason, String? referenceId);
  Future<List<StockMovementDto>> getMovementsByDateRange(DateTime start, DateTime end);
}
