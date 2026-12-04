/// Entidad ExchangeRate para el dominio de exchange_rates.
library;

import 'package:decimal/decimal.dart';

/// Tasa de cambio observada en un momento dado.
///
/// Incluye tasas de compra y venta por separado para permitir
/// conversiones y cálculos según el contexto de compra o venta.
class ExchangeRate {
  final String id;
  final String fromCurrencyId;
  final String toCurrencyId;
  /// Tasa de referencia (mid rate).
  final Decimal rate;
  /// Tasa de compra: cuánto se paga por una unidad de la moneda extranjera.
  final Decimal buyRate;
  /// Tasa de venta: cuánto se cobra por una unidad de la moneda extranjera.
  final Decimal sellRate;
  final DateTime recordedAt;
  final bool isCurrent;

  const ExchangeRate({
    required this.id,
    required this.fromCurrencyId,
    required this.toCurrencyId,
    required this.rate,
    required this.buyRate,
    required this.sellRate,
    required this.recordedAt,
    required this.isCurrent,
  });

  /// Crea una ExchangeRate a partir de datos de la base de datos.
  factory ExchangeRate.fromMap(Map<String, dynamic> map) => ExchangeRate(
    id: map['id'] as String,
    fromCurrencyId: map['from_currency_id'] as String,
    toCurrencyId: map['to_currency_id'] as String,
    rate: Decimal.parse(map['rate'].toString()),
    buyRate: Decimal.parse(map['buy_rate'].toString()),
    sellRate: Decimal.parse(map['sell_rate'].toString()),
    recordedAt: DateTime.parse(map['recorded_at'] as String),
    isCurrent: map['is_current'] == 1,
  );

  /// Mapa para inserción en base de datos.
  Map<String, dynamic> toMap() => {
    'id': id,
    'from_currency_id': fromCurrencyId,
    'to_currency_id': toCurrencyId,
    'rate': rate.toString(),
    'buy_rate': buyRate.toString(),
    'sell_rate': sellRate.toString(),
    'recorded_at': recordedAt.toIso8601String(),
    'is_current': isCurrent ? 1 : 0,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExchangeRate && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}