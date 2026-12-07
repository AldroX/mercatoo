/// Implementación del repositorio de alertas de ganancia.

library;

import 'package:decimal/decimal.dart';

import 'package:mercatto/features/profit_alerts/data/datasources/profit_alert_local_datasource_interface.dart';
import 'package:mercatto/features/profit_alerts/data/mappers/minimum_margin_config_mapper.dart';
import 'package:mercatto/features/profit_alerts/data/mappers/profit_alert_mapper.dart';
import 'package:mercatto/features/profit_alerts/domain/entities/minimum_margin_config.dart';
import 'package:mercatto/features/profit_alerts/domain/entities/profit_alert.dart';
import 'package:mercatto/features/profit_alerts/domain/repositories/profit_alert_repository.dart';

class ProfitAlertRepositoryImpl implements ProfitAlertRepository {
  final ProfitAlertLocalDatasourceInterface _datasource;

  ProfitAlertRepositoryImpl(this._datasource);

  @override
  Future<List<MinimumMarginConfig>> getAllMarginConfigs() async {
    final dtos = await _datasource.getAllMarginConfigs();
    return dtos.map<MinimumMarginConfig>((dto) => MinimumMarginConfigMapper.toDomain(dto)).toList();
  }

  @override
  Future<MinimumMarginConfig?> getMarginConfigById(String id) async {
    final dto = await _datasource.getMarginConfigById(id);
    if (dto == null) return null;
    return MinimumMarginConfigMapper.toDomain(dto);
  }

  @override
  Future<MinimumMarginConfig?> getMarginConfigForProduct(
    String productId,
  ) async {
    final dto = await _datasource.getMarginConfigForProduct(productId);
    if (dto == null) return null;
    return MinimumMarginConfigMapper.toDomain(dto);
  }

  @override
  Future<String> saveMarginConfig(MinimumMarginConfig config) async {
    final dto = MinimumMarginConfigMapper.toDto(config);
    return await _datasource.insertMarginConfig(dto);
  }

  @override
  Future<void> deleteMarginConfig(String id) async {
    await _datasource.deleteMarginConfig(id);
  }

  @override
  Future<List<ProfitAlert>> getAllAlerts() async {
    final dtos = await _datasource.getAllAlerts();
    return dtos.map<ProfitAlert>((dto) => ProfitAlertMapper.toDomain(dto)).toList();
  }

  @override
  Future<ProfitAlert?> getAlertById(String id) async {
    final dto = await _datasource.getAlertById(id);
    if (dto == null) return null;
    return ProfitAlertMapper.toDomain(dto);
  }

  @override
  Future<List<ProfitAlert>> getActiveAlerts() async {
    final dtos = await _datasource.getActiveAlerts();
    return dtos.map<ProfitAlert>((dto) => ProfitAlertMapper.toDomain(dto)).toList();
  }

  @override
  Future<List<ProfitAlert>> getResolvedAlerts() async {
    final dtos = await _datasource.getResolvedAlerts();
    return dtos.map<ProfitAlert>((dto) => ProfitAlertMapper.toDomain(dto)).toList();
  }

  @override
  Future<String> saveAlert(ProfitAlert alert) async {
    final dto = ProfitAlertMapper.toDto(alert);
    return await _datasource.insertAlert(dto);
  }

  @override
  Future<void> resolveAlert(String id) async {
    await _datasource.resolveAlert(id);
  }

  @override
  Future<void> resolveAllAlerts() async {
    await _datasource.resolveAllAlerts();
  }
}
