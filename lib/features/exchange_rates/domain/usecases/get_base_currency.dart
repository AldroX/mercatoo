/// Caso de uso: obtener moneda base (CUP).
library;

import 'package:mercatto/core/errors/either.dart';
import '../repositories/exchange_rate_repository.dart';
import '../entities/currency.dart';

class GetBaseCurrency {
  final ExchangeRateRepository repository;

  GetBaseCurrency(this.repository);

  Future<Either<Failure, CurrencyDomain>> call() async {
    try {
      final currency = await repository.getBaseCurrency();
      return right(currency);
    } catch (e) {
      return left(DatabaseFailure(message: 'Error obteniendo moneda base: $e'));
    }
  }
}