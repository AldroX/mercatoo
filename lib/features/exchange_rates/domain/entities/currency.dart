/// Entidad Currency para el dominio de exchange_rates.
library;

import 'package:mercatto/core/money/money.dart';

/// Moneda en el dominio de exchange_rates.
/// Delegada a core/money/money.dart::Currency para evitar duplicación.
class CurrencyDomain {
  final Currency currency;

  const CurrencyDomain(this.currency);

  String get id => currency.code;
  String get code => currency.code;
  String get name => currency.code;
  String get symbol => currency.symbol;
  int get decimals => currency.decimals;
  bool get isBase => currency.isBase;

  factory CurrencyDomain.cup() => CurrencyDomain(Currency.cup);
  factory CurrencyDomain.usd() => CurrencyDomain(Currency.usd);
  factory CurrencyDomain.eur() => CurrencyDomain(Currency.eur);
  factory CurrencyDomain.usdt() => CurrencyDomain(Currency.usdt);

  static List<CurrencyDomain> all() =>
      Currency.all().map((c) => CurrencyDomain(c)).toList();
}