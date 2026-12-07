/// Contrato de repositorio de alertas de margen de ganancia.

library;

import 'package:mercatto/features/profit_alerts/domain/entities/minimum_margin_config.dart';
import 'package:mercatto/features/profit_alerts/domain/entities/profit_alert.dart';

abstract class ProfitAlertRepository {
  Future<List<MinimumMarginConfig>> getAllMarginConfigs();
  Future<MinimumMarginConfig?> getMarginConfigById(String id);
  Future<MinimumMarginConfig?> getMarginConfigForProduct(String productId);
  Future<String> saveMarginConfig(MinimumMarginConfig config);
  Future<void> deleteMarginConfig(String id);

  Future<List<ProfitAlert>> getAllAlerts();
  Future<ProfitAlert?> getAlertById(String id);
  Future<List<ProfitAlert>> getActiveAlerts();
  Future<List<ProfitAlert>> getResolvedAlerts();
  Future<String> saveAlert(ProfitAlert alert);
  Future<void> resolveAlert(String id);
  Future<void> resolveAllAlerts();
}
