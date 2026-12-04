/// Taxonomía de errores del dominio y de infraestructura.
///
/// Cada [Failure] tiene un [code] único y un [message] legible para el usuario.
/// [Either] se usa para devolver resultados de operaciones que pueden fallar
/// sin usar excepciones.
library;

/// Clase base para todos los errores controlados de la aplicación.
class Failure {
  final String code;
  final String message;

  const Failure({required this.code, required this.message});

  @override
  String toString() => 'Failure($code: $message)';
}

/// Error de base de datos (Drift/SQLite).
class DatabaseFailure extends Failure {
  const DatabaseFailure({required super.message}) : super(code: 'DATABASE_ERROR');
}

/// Error de validación de entrada (dominio).
class ValidationFailure extends Failure {
  const ValidationFailure({required super.message}) : super(code: 'VALIDATION_ERROR');
}

/// Error de entidad no encontrada.
class NotFoundFailure extends Failure {
  const NotFoundFailure({required super.message}) : super(code: 'NOT_FOUND');
}

/// Error de reglas de negocio (dominio).
class BusinessRuleFailure extends Failure {
  const BusinessRuleFailure({required super.message}) : super(code: 'BUSINESS_RULE_ERROR');
}

/// Error de conversión monetaria (tipo de cambio).
class ExchangeRateFailure extends Failure {
  const ExchangeRateFailure({required super.message}) : super(code: 'EXCHANGE_RATE_ERROR');
}

/// Resultado de una operación que puede tener éxito o fallo.
sealed class Either<L, R> {
  const Either();

  /// Devuelve true si este [Either] es un [Right].
  bool get isRight => this is Right<L, R>;

  /// Devuelve true si este [Either] es un [Left].
  bool get isLeft => this is Left<L, R>;

  /// Ejecuta [onLeft] si es un [Left], [onRight] si es un [Right].
  T fold<T>(T Function(L left) onLeft, T Function(R right) onRight) {
    if (this is Left<L, R>) {
      return onLeft((this as Left<L, R>).value);
    }
    return onRight((this as Right<L, R>).value);
  }

  /// Devuelve el valor derecho o lanza [exception] si es un [Left].
  R getOrThrow([Object? exception]) {
    if (this is Left<L, R>) {
      throw exception ?? 'Either is Left';
    }
    return (this as Right<L, R>).value;
  }

  /// Devuelve el valor derecho o [orElse] si es un [Left].
  R getOrElse(R Function(L left) orElse) {
    if (this is Left<L, R>) {
      return orElse((this as Left<L, R>).value);
    }
    return (this as Right<L, R>).value;
  }

  /// Devuelve el valor derecho o un valor por defecto si es un [Left].
  R getOrDefault(R defaultValue) {
    if (this is Left<L, R>) {
      return defaultValue;
    }
    return (this as Right<L, R>).value;
  }
}

/// Resultado exitoso.
class Right<L, R> extends Either<L, R> {
  final R value;
  const Right(this.value);
}

/// Resultado con error.
class Left<L, R> extends Either<L, R> {
  final L value;
  const Left(this.value);
}

/// Constructor de éxito.
Right<L, R> right<L, R>(R value) => Right(value);

/// Constructor de error.
Left<L, R> left<L, R>(L value) => Left(value);