/// DTO de tasa de cambio para la capa de datos.
class ExchangeRateDto {
  final String id;
  final String fromCurrencyId;
  final String toCurrencyId;
  final String rate;
  final String buyRate;
  final String sellRate;
  final String recordedAt;
  final bool isCurrent;

  const ExchangeRateDto({
    required this.id,
    required this.fromCurrencyId,
    required this.toCurrencyId,
    required this.rate,
    required this.buyRate,
    required this.sellRate,
    required this.recordedAt,
    required this.isCurrent,
  });

  /// Crea un DTO a partir de un mapa de la base de datos.
  factory ExchangeRateDto.fromMap(Map<String, dynamic> map) => ExchangeRateDto(
    id: map['id'] as String,
    fromCurrencyId: map['from_currency_id'] as String,
    toCurrencyId: map['to_currency_id'] as String,
    rate: map['rate'] as String,
    buyRate: map['buy_rate'] as String,
    sellRate: map['sell_rate'] as String,
    recordedAt: map['recorded_at'] as String,
    isCurrent: map['is_current'] == 1,
  );

  /// Convierte a mapa para inserción en la base de datos.
  Map<String, dynamic> toMap() => {
    'id': id,
    'from_currency_id': fromCurrencyId,
    'to_currency_id': toCurrencyId,
    'rate': rate,
    'buy_rate': buyRate,
    'sell_rate': sellRate,
    'recorded_at': recordedAt,
    'is_current': isCurrent ? 1 : 0,
  };
}