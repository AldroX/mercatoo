/// Caso de uso: registrar nueva tasa de cambio.
library;

import 'package:mercatto/core/errors/either.dart';
import '../repositories/exchange_rate_repository.dart';
import '../entities/exchange_rate.dart';

class RecordExchangeRate {
  final ExchangeRateRepository repository;

  RecordExchangeRate(this.repository);

  Future<Either<Failure, String>> call(ExchangeRate rate) async {
    try {
      final id = await repository.recordExchangeRate(rate);
      return right(id);
    } catch (e) {
      return left(DatabaseFailure(message: 'Error registrando tasa de cambio: $e'));
    }
  }
}