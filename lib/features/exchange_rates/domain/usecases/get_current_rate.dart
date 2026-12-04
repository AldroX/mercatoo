/// Caso de uso: obtener tasa de cambio actual.
library;

import 'package:mercatto/core/errors/either.dart';
import '../repositories/exchange_rate_repository.dart';
import '../entities/exchange_rate.dart';

class GetCurrentRate {
  final ExchangeRateRepository repository;

  GetCurrentRate(this.repository);

  Future<Either<Failure, ExchangeRate?>> call(
    String fromCurrencyId,
    String toCurrencyId,
  ) async {
    try {
      final rate = await repository.getCurrentRate(fromCurrencyId, toCurrencyId);
      return right(rate);
    } catch (e) {
      return left(DatabaseFailure(message: 'Error obteniendo tasa actual: $e'));
    }
  }
}