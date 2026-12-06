/// Tasa de cambio entre dos monedas.

library;

import 'package:decimal/decimal.dart';

class ExchangeRate {
  final String id;
  final String fromCurrencyId;
  final String toCurrencyId;
  final Decimal rate;
  final DateTime recordedAt;
  final bool isCurrent;

  const ExchangeRate({
    required this.id,
    required this.fromCurrencyId,
    required this.toCurrencyId,
    required this.rate,
    required this.recordedAt,
    this.isCurrent = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExchangeRate &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
