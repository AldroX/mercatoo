/// Moneda para el sistema de tasas de cambio.
class Currency {
  final String id;
  final String code;
  final String name;
  final String symbol;
  final bool isBase;

  const Currency({
    required this.id,
    required this.code,
    required this.name,
    required this.symbol,
    this.isBase = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Currency && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}