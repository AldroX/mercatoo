/// Casos de uso para combos.

library;

import 'package:decimal/decimal.dart';
import 'package:mercatto/core/errors/either.dart';
import '../entities/combo.dart';
import '../entities/combo_cost_snapshot.dart';
import '../entities/combo_item.dart';
import '../repositories/combo_repository.dart';

/// Caso de uso: obtener todos los combos.
class GetAllCombos {
  final ComboRepository repository;

  GetAllCombos(this.repository);

  Future<Either<Failure, List<Combo>>> call() async {
    try {
      final combos = await repository.getAllCombos();
      return right(combos);
    } catch (e) {
      return left(Failure.database(message: 'Error obteniendo combos: $e'));
    }
  }
}

/// Caso de uso: obtener combo por ID.
class GetComboById {
  final ComboRepository repository;

  GetComboById(this.repository);

  Future<Either<Failure, Combo>> call(String id) async {
    try {
      final combo = await repository.getComboById(id);
      if (combo == null) {
        return left(Failure.database(message: 'Combo no encontrado: $id'));
      }
      return right(combo);
    } catch (e) {
      return left(Failure.database(message: 'Error obteniendo combo: $e'));
    }
  }
}

/// Caso de uso: crear combo.
class CreateCombo {
  final ComboRepository repository;

  CreateCombo(this.repository);

  Future<Either<Failure, String>> call(Combo combo) async {
    try {
      final id = await repository.createCombo(combo);
      return right(id);
    } catch (e) {
      return left(Failure.database(message: 'Error creando combo: $e'));
    }
  }
}

/// Caso de uso: actualizar combo.
class UpdateCombo {
  final ComboRepository repository;

  UpdateCombo(this.repository);

  Future<Either<Failure, void>> call(Combo combo) async {
    try {
      await repository.updateCombo(combo);
      return right(null);
    } catch (e) {
      return left(Failure.database(message: 'Error actualizando combo: $e'));
    }
  }
}

/// Caso de uso: eliminar combo.
class DeleteCombo {
  final ComboRepository repository;

  DeleteCombo(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    try {
      await repository.deleteCombo(id);
      return right(null);
    } catch (e) {
      return left(Failure.database(message: 'Error eliminando combo: $e'));
    }
  }
}

/// Caso de uso: agregar ítem a combo.
class AddComboItem {
  final ComboRepository repository;

  AddComboItem(this.repository);

  Future<Either<Failure, String>> call(ComboItem item) async {
    try {
      final id = await repository.addComboItem(item);
      return right(id);
    } catch (e) {
      return left(Failure.database(message: 'Error agregando ítem: $e'));
    }
  }
}

/// Caso de uso: actualizar ítem de combo.
class UpdateComboItem {
  final ComboRepository repository;

  UpdateComboItem(this.repository);

  Future<Either<Failure, void>> call(ComboItem item) async {
    try {
      await repository.updateComboItem(item);
      return right(null);
    } catch (e) {
      return left(Failure.database(message: 'Error actualizando ítem: $e'));
    }
  }
}

/// Caso de uso: eliminar ítem de combo.
class DeleteComboItem {
  final ComboRepository repository;

  DeleteComboItem(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    try {
      await repository.deleteComboItem(id);
      return right(null);
    } catch (e) {
      return left(Failure.database(message: 'Error eliminando ítem: $e'));
    }
  }
}

/// Caso de uso: calcular totales del combo.
class CalculateComboTotals {
  final ComboRepository repository;

  CalculateComboTotals(this.repository);

  Future<Either<Failure, ComboCalculationResult>> call(String comboId) async {
    try {
      final result = await repository.calculateComboTotals(comboId);
      return right(result);
    } catch (e) {
      return left(Failure.database(message: 'Error calculando totales: $e'));
    }
  }
}

/// Caso de uso: configurar ganancia por producto en un combo.
class SetComboItemProfitMargin {
  final ComboRepository repository;

  SetComboItemProfitMargin(this.repository);

  Future<Either<Failure, void>> call(
    String itemId,
    Decimal profitMarginPct,
  ) async {
    try {
      // Obtener el ítem actual para actualizar solo el margen
      // Nota: necesitaríamos un método getComboItemById en el repositorio
      // Por ahora, el flujo sería: obtener items, encontrar el item, actualizar
      return left(Failure.database(
        message: 'Use updateComboItem with modified profit margin',
      ));
    } catch (e) {
      return left(Failure.database(message: 'Error configurando ganancia: $e'));
    }
  }
}

/// Caso de uso: configurar ganancia general del combo.
class SetComboDefaultProfitMargin {
  final ComboRepository repository;

  SetComboDefaultProfitMargin(this.repository);

  Future<Either<Failure, void>> call(
    String comboId,
    Decimal profitMarginPct,
  ) async {
    try {
      final combo = await repository.getComboById(comboId);
      if (combo == null) {
        return left(Failure.database(message: 'Combo no encontrado: $comboId'));
      }
      final updated = Combo(
        id: combo.id,
        name: combo.name,
        description: combo.description,
        defaultProfitMarginPct: profitMarginPct,
        isActive: combo.isActive,
        createdAt: combo.createdAt,
        updatedAt: DateTime.now(),
      );
      await repository.updateCombo(updated);
      return right(null);
    } catch (e) {
      return left(Failure.database(message: 'Error configurando ganancia: $e'));
    }
  }
}

/// Caso de uso: calcular costo del combo con una tasa de cambio específica.
class CalculateComboCostWithExchangeRate {
  final ComboRepository repository;

  CalculateComboCostWithExchangeRate(this.repository);

  Future<Either<Failure, ComboCostSnapshot>> call(
    String comboId,
    String exchangeRateId,
  ) async {
    try {
      final result = await repository.calculateComboCostWithExchangeRate(comboId, exchangeRateId);
      return right(result);
    } catch (e) {
      return left(Failure.database(message: 'Error calculando costo con tasa: $e'));
    }
  }
}

/// Caso de uso: guardar un snapshot de costo de combo.
class SaveComboCostSnapshot {
  final ComboRepository repository;

  SaveComboCostSnapshot(this.repository);

  Future<Either<Failure, String>> call(ComboCostSnapshot snapshot) async {
    try {
      final id = await repository.saveComboCostSnapshot(snapshot);
      return right(id);
    } catch (e) {
      return left(Failure.database(message: 'Error guardando snapshot de costo: $e'));
    }
  }
}

/// Caso de uso: obtener snapshots de costo de un combo.
class GetComboCostSnapshots {
  final ComboRepository repository;

  GetComboCostSnapshots(this.repository);

  Future<Either<Failure, List<ComboCostSnapshot>>> call(String comboId) async {
    try {
      final snapshots = await repository.getComboCostSnapshots(comboId);
      return right(snapshots);
    } catch (e) {
      return left(Failure.database(message: 'Error obteniendo snapshots de costo: $e'));
    }
  }
}

/// Caso de uso: obtener el snapshot de costo más reciente de un combo.
class GetLatestComboCostSnapshot {
  final ComboRepository repository;

  GetLatestComboCostSnapshot(this.repository);

  Future<Either<Failure, ComboCostSnapshot?>> call(String comboId) async {
    try {
      final snapshot = await repository.getLatestComboCostSnapshot(comboId);
      return right(snapshot);
    } catch (e) {
      return left(Failure.database(message: 'Error obteniendo snapshot de costo: $e'));
    }
  }
}
