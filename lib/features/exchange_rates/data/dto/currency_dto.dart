/// DTO de moneda para la capa de datos.
class CurrencyDto {
  final String id;
  final String code;
  final String name;
  final String symbol;
  final int decimals;
  final bool isBase;

  const CurrencyDto({
    required this.id,
    required this.code,
    required this.name,
    required this.symbol,
    required this.decimals,
    required this.isBase,
  });

  /// Crea un DTO a partir de un mapa de la base de datos.
  factory CurrencyDto.fromMap(Map<String, dynamic> map) => CurrencyDto(
    id: map['id'] as String,
    code: map['code'] as String,
    name: map['name'] as String,
    symbol: map['symbol'] as String,
    decimals: map['decimals'] as int,
    isBase: map['is_base'] == 1,
  );

  /// Convierte a mapa para inserción en la base de datos.
  Map<String, dynamic> toMap() => {
    'id': id,
    'code': code,
    'name': name,
    'symbol': symbol,
    'decimals': decimals,
    'is_base': isBase ? 1 : 0,
  };
}