/// Caso de uso: obtener todas las monedas.
library;

import 'package:mercatto/core/errors/either.dart';
import '../repositories/exchange_rate_repository.dart';
import '../entities/currency.dart';

class GetCurrencies {
  final ExchangeRateRepository repository;

  GetCurrencies(this.repository);

  Future<Either<Failure, List<CurrencyDomain>>> call() async {
    try {
      final currencies = await repository.getCurrencies();
      return right(currencies);
    } catch (e) {
      return left(DatabaseFailure(message: 'Error obteniendo monedas: $e'));
    }
  }
}