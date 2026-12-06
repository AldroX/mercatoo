import 'package:decimal/decimal.dart';

class ExchangeRateDto {
  final String id;
  final String fromCurrencyId;
  final String toCurrencyId;
  final Decimal rate;
  final DateTime recordedAt;
  final bool isCurrent;

  const ExchangeRateDto({
    required this.id,
    required this.fromCurrencyId,
    required this.toCurrencyId,
    required this.rate,
    required this.recordedAt,
    this.isCurrent = false,
  });

  factory ExchangeRateDto.fromMap(Map<String, dynamic> map) => ExchangeRateDto(
    id: map['id'] as String,
    fromCurrencyId: map['from_currency_id'] as String,
    toCurrencyId: map['to_currency_id'] as String,
    rate: Decimal.parse(map['rate'].toString()),
    recordedAt: DateTime.parse(map['recorded_at'] as String),
    isCurrent: map['is_current'] as bool? ?? false,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'from_currency_id': fromCurrencyId,
    'to_currency_id': toCurrencyId,
    'rate': rate.toString(),
    'recorded_at': recordedAt.toIso8601String(),
    'is_current': isCurrent,
  };

  ExchangeRateDto copyWith({
    String? id,
    String? fromCurrencyId,
    String? toCurrencyId,
    Decimal? rate,
    DateTime? recordedAt,
    bool? isCurrent,
  }) {
    return ExchangeRateDto(
      id: id ?? this.id,
      fromCurrencyId: fromCurrencyId ?? this.fromCurrencyId,
      toCurrencyId: toCurrencyId ?? this.toCurrencyId,
      rate: rate ?? this.rate,
      recordedAt: recordedAt ?? this.recordedAt,
      isCurrent: isCurrent ?? this.isCurrent,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExchangeRateDto && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
