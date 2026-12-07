/// Contrato del datasource local de alertas de ganancia.

library;

import 'package:mercatto/features/profit_alerts/data/dto/minimum_margin_config_dto.dart';
import 'package:mercatto/features/profit_alerts/data/dto/profit_alert_dto.dart';

abstract class ProfitAlertLocalDatasourceInterface {
  Future<List<MinimumMarginConfigDto>> getAllMarginConfigs();
  Future<MinimumMarginConfigDto?> getMarginConfigById(String id);
  Future<MinimumMarginConfigDto?> getMarginConfigForProduct(String productId);
  Future<String> insertMarginConfig(MinimumMarginConfigDto config);
  Future<void> updateMarginConfig(MinimumMarginConfigDto config);
  Future<void> deleteMarginConfig(String id);

  Future<List<ProfitAlertDto>> getAllAlerts();
  Future<ProfitAlertDto?> getAlertById(String id);
  Future<List<ProfitAlertDto>> getActiveAlerts();
  Future<List<ProfitAlertDto>> getResolvedAlerts();
  Future<String> insertAlert(ProfitAlertDto alert);
  Future<void> resolveAlert(String id);
  Future<void> resolveAllAlerts();
}
