/// Casos de uso para alertas de ganancia mínima.

library;

import 'package:decimal/decimal.dart';
import 'package:mercatto/core/errors/either.dart';
import '../entities/minimum_margin_config.dart';
import '../entities/profit_alert.dart';
import '../repositories/profit_alert_repository.dart';

/// Caso de uso: guardar configuración de margen mínimo.
class SaveMinimumMarginConfig {
  final ProfitAlertRepository repository;

  SaveMinimumMarginConfig(this.repository);

  Future<Either<Failure, String>> call(MinimumMarginConfig config) async {
    try {
      final id = await repository.saveMarginConfig(config);
      return right(id);
    } catch (e) {
      return left(Failure.database(message: 'Error guardando configuración: $e'));
    }
  }
}

/// Caso de uso: obtener configuración de margen para un producto.
class GetMarginConfigForProduct {
  final ProfitAlertRepository repository;

  GetMarginConfigForProduct(this.repository);

  Future<Either<Failure, MinimumMarginConfig?>> call(String productId) async {
    try {
      final config = await repository.getMarginConfigForProduct(productId);
      return right(config);
    } catch (e) {
      return left(Failure.database(message: 'Error obteniendo configuración: $e'));
    }
  }
}

/// Caso de uso: obtener todas las configuraciones.
class GetAllMarginConfigs {
  final ProfitAlertRepository repository;

  GetAllMarginConfigs(this.repository);

  Future<Either<Failure, List<MinimumMarginConfig>>> call() async {
    try {
      final configs = await repository.getAllMarginConfigs();
      return right(configs);
    } catch (e) {
      return left(Failure.database(message: 'Error obteniendo configuraciones: $e'));
    }
  }
}

/// Caso de uso: calcular margen de un producto y generar alerta si es necesario.
class CalculateProductMargin {
  final ProfitAlertRepository repository;

  CalculateProductMargin(this.repository);

  Future<Either<Failure, ProfitAlert?>> call(
    String productId,
    String productName,
    Decimal currentMarginPct,
  ) async {
    try {
      final config = await repository.getMarginConfigForProduct(productId);
      if (config == null || !config.isActive) {
        return right(null);
      }

      if (currentMarginPct < config.minMarginPct) {
        final shortfallPct = config.minMarginPct - currentMarginPct;
        final alert = ProfitAlert(
          id: 'alert-${productId}-${DateTime.now().millisecondsSinceEpoch}',
          productId: productId,
          productName: productName,
          currentMarginPct: currentMarginPct,
          minMarginPct: config.minMarginPct,
          shortfallPct: shortfallPct,
          detectedAt: DateTime.now(),
          isResolved: false,
        );
        final id = await repository.saveAlert(alert);
        return right(alert.copyWith(id: id));
      }
      return right(null);
    } catch (e) {
      return left(Failure.database(message: 'Error calculando margen: $e'));
    }
  }
}

/// Caso de uso: obtener todas las alertas activas.
class GetActiveProfitAlerts {
  final ProfitAlertRepository repository;

  GetActiveProfitAlerts(this.repository);

  Future<Either<Failure, List<ProfitAlert>>> call() async {
    try {
      final alerts = await repository.getActiveAlerts();
      return right(alerts);
    } catch (e) {
      return left(Failure.database(message: 'Error obteniendo alertas: $e'));
    }
  }
}

/// Caso de uso: resolver una alerta.
class ResolveProfitAlert {
  final ProfitAlertRepository repository;

  ResolveProfitAlert(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    try {
      await repository.resolveAlert(id);
      return right(null);
    } catch (e) {
      return left(Failure.database(message: 'Error resolviendo alerta: $e'));
    }
  }
}

/// Caso de uso: resolver todas las alertas.
class ResolveAllProfitAlerts {
  final ProfitAlertRepository repository;

  ResolveAllProfitAlerts(this.repository);

  Future<Either<Failure, void>> call() async {
    try {
      await repository.resolveAllAlerts();
      return right(null);
    } catch (e) {
      return left(Failure.database(message: 'Error resolviendo alertas: $e'));
    }
  }
}

/// Caso de uso: calcular margen para todos los productos con configuración.
class CalculateAllProductMargins {
  final ProfitAlertRepository repository;

  CalculateAllProductMargins(this.repository);

  Future<Either<Failure, List<ProfitAlert>>> call(
    Map<String, Map<String, dynamic>> productMargins,
  ) async {
    try {
      final alerts = <ProfitAlert>[];
      for (final entry in productMargins.entries) {
        final productId = entry.key;
        final productData = entry.value;
        final productName = productData['name'] as String? ?? productId;
        final currentMargin = Decimal.parse(
          productData['margin']?.toString() ?? '0',
        );

        final result = await CalculateProductMargin(repository).call(
          productId,
          productName,
          currentMargin,
        );
        final alert = result.fold(
          (failure) => null,
          (alert) => alert,
        );
        if (alert != null) {
          alerts.add(alert);
        }
      }
      return right(alerts);
    } catch (e) {
      return left(Failure.database(message: 'Error calculando márgenes: $e'));
    }
  }
}

/// Extensión para agregar id a ProfitAlert (método auxiliar).
extension ProfitAlertExtension on ProfitAlert {
  ProfitAlert copyWith({String? id}) {
    return ProfitAlert(
      id: id ?? this.id,
      productId: this.productId,
      productName: this.productName,
      comboId: this.comboId,
      comboName: this.comboName,
      currentMarginPct: this.currentMarginPct,
      minMarginPct: this.minMarginPct,
      shortfallPct: this.shortfallPct,
      detectedAt: this.detectedAt,
      isResolved: this.isResolved,
      resolvedAt: this.resolvedAt,
    );
  }
}
