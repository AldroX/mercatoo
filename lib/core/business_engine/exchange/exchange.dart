/// Convertidor de monedas usando tasas de cambio.
///
/// Cálculos de conversión monetaria puros, testeables sin Flutter ni base de datos.
/// Soporta tasas de compra y venta por separado.
library;

import 'package:decimal/decimal.dart';
import 'package:mercatto/core/money/money.dart';

/// Tipo de operación de conversión.
enum ConversionType { buy, sell }

/// Convierte entre monedas usando una tasa dada.
/// `rate` significa: 1 unidad de `from` = `rate` unidades de `to`.
class CurrencyConverter {
  /// Convierte un importe de una moneda a otra usando una tasa específica.
  /// `rate` significa: 1 unidad de `from` = `rate` unidades de `to`.
  Money convert(Money amount, Currency targetCurrency, Decimal rate) {
    return amount.convert(rate, targetCurrency);
  }

  /// Convierte usando la tasa de compra (buy rate).
  /// Se usa cuando la aplicación compra moneda extranjera al usuario.
  Money convertWithBuyRate(
    Money amount,
    Currency targetCurrency,
    Decimal buyRate,
  ) {
    return amount.convert(buyRate, targetCurrency);
  }

  /// Convierte usando la tasa de venta (sell rate).
  /// Se usa cuando la aplicación vende moneda extranjera al usuario.
  Money convertWithSellRate(
    Money amount,
    Currency targetCurrency,
    Decimal sellRate,
  ) {
    return amount.convert(sellRate, targetCurrency);
  }

  /// Convierte automáticamente usando la tasa adecuada según el tipo de operación.
  /// - [ConversionType.buy]: usa buyRate (la aplicación compra, paga menos al usuario)
  /// - [ConversionType.sell]: usa sellRate (la aplicación vende, cobra más al usuario)
  Money convertWithType(
    Money amount,
    Currency targetCurrency,
    ConversionType type,
    Decimal buyRate,
    Decimal sellRate,
  ) {
    switch (type) {
      case ConversionType.buy:
        return convertWithBuyRate(amount, targetCurrency, buyRate);
      case ConversionType.sell:
        return convertWithSellRate(amount, targetCurrency, sellRate);
    }
  }

  /// Aplica la regla de precio CUP: priceUSD × (usdToCupRate + cupSurcharge).
  /// El surcharge se añade a la tasa, no al monto resultante.
  Money usdToCup({
    required Money usdAmount,
    required Decimal usdToCupRate,
    required Decimal cupSurcharge,
  }) {
    if (usdAmount.currency.code != 'USD') {
      throw ArgumentError('El monto de entrada debe estar en USD');
    }
    final effectiveRate = usdToCupRate + cupSurcharge;
    return usdAmount.convert(effectiveRate, Currency.cup);
  }

  /// Aplica la regla de precio CUP usando tasa de compra.
  Money usdToCupBuy({
    required Money usdAmount,
    required Decimal usdToCupBuyRate,
    required Decimal cupSurcharge,
  }) {
    if (usdAmount.currency.code != 'USD') {
      throw ArgumentError('El monto de entrada debe estar en USD');
    }
    final effectiveRate = usdToCupBuyRate + cupSurcharge;
    return usdAmount.convert(effectiveRate, Currency.cup);
  }

  /// Aplica la regla de precio CUP usando tasa de venta.
  Money usdToCupSell({
    required Money usdAmount,
    required Decimal usdToCupSellRate,
    required Decimal cupSurcharge,
  }) {
    if (usdAmount.currency.code != 'USD') {
      throw ArgumentError('El monto de entrada debe estar en USD');
    }
    final effectiveRate = usdToCupSellRate + cupSurcharge;
    return usdAmount.convert(effectiveRate, Currency.cup);
  }
}

/// Resolvedor de tasas de cambio actuales.
///
/// Busca la tasa actual (is_current = true) para un par de monedas.
class ExchangeRateResolver {
  /// Resuelve la tasa actual para un par (from → to).
  /// Retorna null si no existe tasa registrada.
  Decimal? resolveCurrentRate({
    required String fromCurrencyId,
    required String toCurrencyId,
    required List<Map<String, dynamic>> rates,
  }) {
    final current = rates.where((r) {
      return r['from_currency_id'] == fromCurrencyId &&
          r['to_currency_id'] == toCurrencyId &&
          r['is_current'] == true;
    });

    if (current.isEmpty) return null;

    return Decimal.parse(current.first['rate'].toString());
  }

  /// Resuelve la tasa de compra actual para un par.
  Decimal? resolveCurrentBuyRate({
    required String fromCurrencyId,
    required String toCurrencyId,
    required List<Map<String, dynamic>> rates,
  }) {
    final current = rates.where((r) {
      return r['from_currency_id'] == fromCurrencyId &&
          r['to_currency_id'] == toCurrencyId &&
          r['is_current'] == true;
    });

    if (current.isEmpty) return null;

    return Decimal.parse(current.first['buy_rate'].toString());
  }

  /// Resuelve la tasa de venta actual para un par.
  Decimal? resolveCurrentSellRate({
    required String fromCurrencyId,
    required String toCurrencyId,
    required List<Map<String, dynamic>> rates,
  }) {
    final current = rates.where((r) {
      return r['from_currency_id'] == fromCurrencyId &&
          r['to_currency_id'] == toCurrencyId &&
          r['is_current'] == true;
    });

    if (current.isEmpty) return null;

    return Decimal.parse(current.first['sell_rate'].toString());
  }

  /// Resuelve la tasa inversa (to → from) a partir de la directa.
  Decimal? resolveInverseRate({
    required Decimal directRate,
  }) {
    if (directRate == Decimal.zero) return null;
    return (Decimal.one / directRate) as Decimal?;
  }
}