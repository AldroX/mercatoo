/// Casos de uso para inventario.

library;

import 'package:decimal/decimal.dart';
import 'package:mercatto/core/errors/either.dart';
import '../entities/stock.dart';
import '../entities/stock_movement.dart';
import '../repositories/stock_repository.dart';

/// Caso de uso: obtener todo el stock.
class GetAllStock {
  final StockRepository repository;

  GetAllStock(this.repository);

  Future<Either<Failure, List<Stock>>> call() async {
    try {
      final stock = await repository.getAllStock();
      return right(stock);
    } catch (e) {
      return left(Failure.database(message: 'Error obteniendo stock: $e'));
    }
  }
}

/// Caso de uso: obtener stock por producto.
class GetStockByProduct {
  final StockRepository repository;

  GetStockByProduct(this.repository);

  Future<Either<Failure, Stock>> call(String productId) async {
    try {
      final stock = await repository.getStockByProduct(productId);
      if (stock == null) {
        return left(Failure.database(message: 'Stock no encontrado para producto: $productId'));
      }
      return right(stock);
    } catch (e) {
      return left(Failure.database(message: 'Error obteniendo stock: $e'));
    }
  }
}

/// Caso de uso: registrar stock inicial.
class RegisterStock {
  final StockRepository repository;

  RegisterStock(this.repository);

  Future<Either<Failure, String>> call(Stock stock) async {
    try {
      final id = await repository.registerStock(stock);
      return right(id);
    } catch (e) {
      return left(Failure.database(message: 'Error registrando stock: $e'));
    }
  }
}

/// Caso de uso: registrar movimiento de inventario.
class RegisterMovement {
  final StockRepository repository;

  RegisterMovement(this.repository);

  Future<Either<Failure, String>> call(StockMovement movement) async {
    try {
      final id = await repository.registerMovement(movement);
      return right(id);
    } catch (e) {
      return left(Failure.database(message: 'Error registrando movimiento: $e'));
    }
  }
}

/// Caso de uso: ajustar inventario.
class AdjustStock {
  final StockRepository repository;

  AdjustStock(this.repository);

  Future<Either<Failure, Stock>> call(
    String productId,
    Decimal newQuantity,
    String reason,
    String? referenceId,
  ) async {
    try {
      final stock = await repository.adjustStock(productId, newQuantity, reason, referenceId);
      return right(stock);
    } catch (e) {
      return left(Failure.database(message: 'Error ajustando inventario: $e'));
    }
  }
}

/// Caso de uso: obtener movimientos por rango de fechas.
class GetMovementsByDateRange {
  final StockRepository repository;

  GetMovementsByDateRange(this.repository);

  Future<Either<Failure, StockMovementResult>> call(DateTime start, DateTime end) async {
    try {
      final result = await repository.getMovementsByDateRange(start, end);
      return right(result);
    } catch (e) {
      return left(Failure.database(message: 'Error obteniendo movimientos: $e'));
    }
  }
}

/// Caso de uso: obtener movimientos por producto.
class GetMovementsByProduct {
  final StockRepository repository;

  GetMovementsByProduct(this.repository);

  Future<Either<Failure, List<StockMovement>>> call(String productId) async {
    try {
      final movements = await repository.getMovementsByProduct(productId);
      return right(movements);
    } catch (e) {
      return left(Failure.database(message: 'Error obteniendo movimientos: $e'));
    }
  }
}
