/// Representación de un importe monetario con su moneda.
///
/// Nunca usar `double` para dinero. Siempre usar [Money] con [Decimal].
library;
import 'package:decimal/decimal.dart';

/// Moneda soportada por la aplicación.
///
/// La moneda base es CUP. Otras: USD, EUR, USDT.
class Currency {
  /// Código ISO de la moneda (ej. 'CUP', 'USD', 'EUR', 'USDT').
  final String code;

  /// Símbolo de visualización (ej. '₱', '$', '€', 'USDT').
  final String symbol;

  /// Decimales para presentación.
  final int decimals;

  /// True si es la moneda base (CUP).
  final bool isBase;

  /// Crea una instancia de [Currency].
  const Currency({
    required this.code,
    required this.symbol,
    required this.decimals,
    required this.isBase,
  });

  /// Moneda base CUP.
  static const cup = Currency(
    code: 'CUP',
    symbol: '₱',
    decimals: 2,
    isBase: true,
  );

  /// Dólar estadounidense.
  static const usd = Currency(
    code: 'USD',
    symbol: '\$',
    decimals: 2,
    isBase: false,
  );

  /// Euro.
  static const eur = Currency(
    code: 'EUR',
    symbol: '€',
    decimals: 2,
    isBase: false,
  );

  /// Tether (USD-pegged stablecoin).
  static const usdt = Currency(
    code: 'USDT',
    symbol: 'USDT',
    decimals: 2,
    isBase: false,
  );

  /// Todas las monedas soportadas.
  static List<Currency> all() => [cup, usd, eur, usdt];

  /// Busca moneda por código. Lanza [ArgumentError] si no existe.
  static Currency fromCode(String code) {
    return all().firstWhere(
      (c) => c.code == code,
      orElse: () => throw ArgumentError('Moneda no soportada: $code'),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Currency && code == other.code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => code;
}

/// Representación de un importe monetario con su moneda.
class Money {
  /// Cantidad monetaria (Decimal para precisión exacta).
  final Decimal amount;

  /// Moneda asociada.
  final Currency currency;

  /// Crea una instancia de [Money].
  const Money(this.amount, this.currency);

  /// Money cero para la moneda dada.
  factory Money.zero(Currency currency) => Money(Decimal.zero, currency);

  /// Money para CUP (moneda base).
  factory Money.cup(Decimal amount) => Money(amount, Currency.cup);

  /// Money para USD.
  factory Money.usd(Decimal amount) => Money(amount, Currency.usd);

  /// Suma dos moneys de la misma moneda.
  Money operator +(Money other) {
    if (currency.code != other.currency.code) {
      throw ArgumentError('Cannot add Money with different currencies: '
          '${currency.code} vs ${other.currency.code}');
    }
    return Money(amount + other.amount, currency);
  }

  /// Resta dos moneys de la misma moneda.
  Money operator -(Money other) {
    if (currency.code != other.currency.code) {
      throw ArgumentError('Cannot subtract Money with different currencies: '
          '${currency.code} vs ${other.currency.code}');
    }
    return Money(amount - other.amount, currency);
  }

  /// Multiplica por un factor decimal.
  Money operator *(Decimal factor) => Money(amount * factor, currency);

  /// Compara igualdad por valor.
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Money &&
        other.currency.code == currency.code &&
        other.amount == amount;
  }

  @override
  int get hashCode => Object.hash(currency.code, amount);

  /// Convierte a otra moneda usando una tasa de cambio.
  /// `rate` significa: 1 unidad de `currency` = `rate` unidades de `targetCurrency`.
  Money convert(Decimal rate, Currency targetCurrency) {
    if (currency.code == targetCurrency.code) {
      return this;
    }
    return Money(amount * rate, targetCurrency);
  }

  /// Aplica una política de redondeo.
  Money round(RoundingPolicy policy) {
    final rounded = switch (policy.mode) {
      RoundingMode.halfUp => _roundToIncrement(amount, policy.increment, RoundingMode.halfUp),
      RoundingMode.halfEven => _roundToIncrement(amount, policy.increment, RoundingMode.halfEven),
      RoundingMode.down => _roundToIncrement(amount, policy.increment, RoundingMode.down),
      RoundingMode.up => _roundToIncrement(amount, policy.increment, RoundingMode.up),
    };
    return Money(rounded, currency);
  }

  Decimal _roundToIncrement(Decimal value, Decimal increment, RoundingMode mode) {
    final scaled = value / increment;
    final rounded = switch (mode) {
      RoundingMode.halfUp => Decimal.parse(scaled.toString()),
      RoundingMode.halfEven => Decimal.parse(scaled.toString()),
      RoundingMode.down => Decimal.parse(scaled.truncate().toString()),
      RoundingMode.up => Decimal.parse(scaled.ceil().toString()),
    };
    return rounded * increment;
  }

  @override
  String toString() => '${currency.symbol} ${amount.toString()}';
}

/// Modos de redondeo disponibles.
enum RoundingMode { halfUp, halfEven, down, up }

/// Política de redondeo para importes monetarios.
class RoundingPolicy {
  /// Modo de redondeo.
  final RoundingMode mode;

  /// Incremento de redondeo (ej. 0.01, 0.05, 0.5, 1).
  final Decimal increment;

  const RoundingPolicy({
    required this.mode,
    required this.increment,
  });

  /// Redondeo al más cercano, 0.5 se va hacia arriba.
  factory RoundingPolicy.halfUp(Decimal increment) =>
      RoundingPolicy(mode: RoundingMode.halfUp, increment: increment);

  /// Redondeo al par más cercano (banker's rounding).
  factory RoundingPolicy.halfEven(Decimal increment) =>
      RoundingPolicy(mode: RoundingMode.halfEven, increment: increment);

  /// Redondeo hacia abajo (truncar).
  factory RoundingPolicy.down(Decimal increment) =>
      RoundingPolicy(mode: RoundingMode.down, increment: increment);

  /// Redondeo hacia arriba.
  factory RoundingPolicy.up(Decimal increment) =>
      RoundingPolicy(mode: RoundingMode.up, increment: increment);
}