/// Implementación en memoria del datasource de alertas de ganancia.

library;

import 'package:mercatto/features/profit_alerts/data/datasources/profit_alert_local_datasource_interface.dart';
import 'package:mercatto/features/profit_alerts/data/dto/minimum_margin_config_dto.dart';
import 'package:mercatto/features/profit_alerts/data/dto/profit_alert_dto.dart';

class ProfitAlertLocalDatasource implements ProfitAlertLocalDatasourceInterface {
  final List<MinimumMarginConfigDto> _configs = [];
  final List<ProfitAlertDto> _alerts = [];

  @override
  Future<List<MinimumMarginConfigDto>> getAllMarginConfigs() async {
    return _configs.toList();
  }

  @override
  Future<MinimumMarginConfigDto?> getMarginConfigById(String id) async {
    return _configs.firstWhere((c) => c.id == id, orElse: () => null as MinimumMarginConfigDto);
  }

  @override
  Future<MinimumMarginConfigDto?> getMarginConfigForProduct(
    String productId,
  ) async {
    return _configs.firstWhere((c) => c.productId == productId, orElse: () => null as MinimumMarginConfigDto);
  }

  @override
  Future<String> insertMarginConfig(MinimumMarginConfigDto config) async {
    _configs.add(config);
    return config.id;
  }

  @override
  Future<void> updateMarginConfig(MinimumMarginConfigDto config) async {
    final index = _configs.indexWhere((c) => c.id == config.id);
    if (index != -1) {
      _configs[index] = config;
    }
  }

  @override
  Future<void> deleteMarginConfig(String id) async {
    _configs.removeWhere((c) => c.id == id);
  }

  @override
  Future<List<ProfitAlertDto>> getAllAlerts() async {
    return _alerts.toList()..sort((a, b) => b.detectedAt.compareTo(a.detectedAt));
  }

  @override
  Future<ProfitAlertDto?> getAlertById(String id) async {
    return _alerts.firstWhere((a) => a.id == id, orElse: () => null as ProfitAlertDto);
  }

  @override
  Future<List<ProfitAlertDto>> getActiveAlerts() async {
    return _alerts.where((a) => a.isActive == '1').toList()
      ..sort((a, b) => b.detectedAt.compareTo(a.detectedAt));
  }

  @override
  Future<List<ProfitAlertDto>> getResolvedAlerts() async {
    return _alerts.where((a) => a.isActive == '0').toList()
      ..sort((a, b) => b.detectedAt.compareTo(a.detectedAt));
  }

  @override
  Future<String> insertAlert(ProfitAlertDto alert) async {
    _alerts.add(alert);
    return alert.id;
  }

  @override
  Future<void> resolveAlert(String id) async {
    final index = _alerts.indexWhere((a) => a.id == id);
    if (index != -1) {
      final alert = _alerts[index];
      _alerts[index] = ProfitAlertDto(
        id: alert.id,
        productId: alert.productId,
        productName: alert.productName,
        comboId: alert.comboId,
        comboName: alert.comboName,
        currentMarginPct: alert.currentMarginPct,
        minMarginPct: alert.minMarginPct,
        shortfallPct: alert.shortfallPct,
        detectedAt: alert.detectedAt,
        isActive: '0',
        resolvedAt: DateTime.now().toIso8601String(),
      );
    }
  }

  @override
  Future<void> resolveAllAlerts() async {
    final now = DateTime.now().toIso8601String();
    for (int i = 0; i < _alerts.length; i++) {
      final alert = _alerts[i];
      if (alert.isActive == '1') {
        _alerts[i] = ProfitAlertDto(
          id: alert.id,
          productId: alert.productId,
          productName: alert.productName,
          comboId: alert.comboId,
          comboName: alert.comboName,
          currentMarginPct: alert.currentMarginPct,
          minMarginPct: alert.minMarginPct,
          shortfallPct: alert.shortfallPct,
          detectedAt: alert.detectedAt,
          isActive: '0',
          resolvedAt: now,
        );
      }
    }
  }
}
