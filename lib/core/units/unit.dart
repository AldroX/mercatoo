/// Unidad de medida para productos.
///
/// Soporta conversión solo dentro de la misma familia (mass, volume, count).
library;
import 'package:decimal/decimal.dart';

class Unit {
  /// Identificador único (UUID).
  final String id;

  /// Símbolo de visualización (ej. 'und', 'kg', 'g', 'lb', 'ml', 'l').
  final String symbol;

  /// Familia: 'count', 'mass', 'volume'.
  final String family;

  /// Factor de conversión hacia la unidad base de la familia.
  final Decimal conversionFactorToBase;

  /// Fecha de creación.
  final DateTime createdAt;

  /// Crea una instancia de [Unit].
  const Unit({
    required this.id,
    required this.symbol,
    required this.family,
    required this.conversionFactorToBase,
    required this.createdAt,
  });

  /// Unidad por defecto: "unidad" (count).
  static Unit get unit => Unit(
    id: 'unit-unidad',
    symbol: 'und',
    family: 'count',
    conversionFactorToBase: Decimal.one,
    createdAt: _defaultDate,
  );

  /// Gramo.
  static Unit get gramo => Unit(
    id: 'unit-gramo',
    symbol: 'g',
    family: 'mass',
    conversionFactorToBase: Decimal.one,
    createdAt: _defaultDate,
  );

  /// Kilogramo.
  static Unit get kilogramo => Unit(
    id: 'unit-kilogramo',
    symbol: 'kg',
    family: 'mass',
    conversionFactorToBase: Decimal.fromInt(1000),
    createdAt: _defaultDate,
  );

  /// Libra.
  static Unit get libra => Unit(
    id: 'unit-libra',
    symbol: 'lb',
    family: 'mass',
    conversionFactorToBase: Decimal.fromInt(454),
    createdAt: _defaultDate,
  );

  /// Mililitro.
  static Unit get mililitro => Unit(
    id: 'unit-mililitro',
    symbol: 'ml',
    family: 'volume',
    conversionFactorToBase: Decimal.one,
    createdAt: _defaultDate,
  );

  /// Litro.
  static Unit get litro => Unit(
    id: 'unit-litro',
    symbol: 'l',
    family: 'volume',
    conversionFactorToBase: Decimal.fromInt(1000),
    createdAt: _defaultDate,
  );

  /// Todas las unidades soportadas.
  static List<Unit> all() => [unit, gramo, kilogramo, libra, mililitro, litro];

  /// Busca unidad por símbolo.
  static Unit fromSymbol(String symbol) {
    return all().firstWhere(
      (u) => u.symbol == symbol,
      orElse: () => throw ArgumentError('Unidad no soportada: $symbol'),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Unit && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => symbol;

  static DateTime get _defaultDate => DateTime(2024, 1, 1);
}

/// Convertidor de unidades dentro de la misma familia.
///
/// Solo permite conversión entre unidades de la misma familia.
class UnitConverter {
  final List<Unit> _units;

  UnitConverter(this._units);

  /// Convierte una cantidad de [fromUnit] a [toUnit].
  /// Lanza [ArgumentError] si las unidades no son de la misma familia.
  Decimal convert(Decimal value, Unit fromUnit, Unit toUnit) {
    if (fromUnit.family != toUnit.family) {
      throw ArgumentError(
        'Cannot convert between different families: ${fromUnit.family} vs ${toUnit.family}',
      );
    }

    if (fromUnit == toUnit) {
      return value;
    }

    // Convertir a base primero, luego a destino.
    final baseValue = value * fromUnit.conversionFactorToBase;
    return (baseValue / toUnit.conversionFactorToBase) as Decimal;
  }

  /// Verifica si dos unidades son compatibles (misma familia).
  bool areCompatible(Unit a, Unit b) => a.family == b.family;

  /// Devuelve la unidad base de una familia (la con factor 1).
  Unit? getBaseUnit(String family) {
    try {
      return _units.firstWhere(
        (u) => u.family == family && u.conversionFactorToBase == Decimal.one,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Familias de unidades soportadas.
class UnitFamilies {
  static const count = 'count';
  static const mass = 'mass';
  static const volume = 'volume';

  static List<String> all() => [count, mass, volume];
}