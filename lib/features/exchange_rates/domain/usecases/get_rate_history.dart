/// Caso de uso: obtener historial de tasas de cambio.
library;

import 'package:mercatto/core/errors/either.dart';
import '../repositories/exchange_rate_repository.dart';
import '../entities/exchange_rate.dart';

class GetRateHistory {
  final ExchangeRateRepository repository;

  GetRateHistory(this.repository);

  Future<Either<Failure, List<ExchangeRate>>> call(
    String fromCurrencyId,
    String toCurrencyId,
  ) async {
    try {
      final history = await repository.getRateHistory(fromCurrencyId, toCurrencyId);
      return right(history);
    } catch (e) {
      return left(DatabaseFailure(message: 'Error obteniendo historial de tasas: $e'));
    }
  }
}