class CurrencyDto {
  final String id;
  final String code;
  final String name;
  final String symbol;
  final bool isBase;

  const CurrencyDto({
    required this.id,
    required this.code,
    required this.name,
    required this.symbol,
    this.isBase = false,
  });

  factory CurrencyDto.fromMap(Map<String, dynamic> map) => CurrencyDto(
    id: map['id'] as String,
    code: map['code'] as String,
    name: map['name'] as String,
    symbol: map['symbol'] as String,
    isBase: map['is_base'] as bool? ?? false,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'code': code,
    'name': name,
    'symbol': symbol,
    'is_base': isBase,
  };

  CurrencyDto copyWith({
    String? id,
    String? code,
    String? name,
    String? symbol,
    bool? isBase,
  }) {
    return CurrencyDto(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      symbol: symbol ?? this.symbol,
      isBase: isBase ?? this.isBase,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CurrencyDto && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
