/// Utilidades generales sin lógica de negocio.
class DateUtils {
  /// Inicio del día (00:00:00.000).
  static DateTime startOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// Fin del día (23:59:59.999).
  static DateTime endOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day, 23, 59, 59, 999);

  /// Formato ISO de solo fecha (YYYY-MM-DD).
  static String dateOnly(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

class StringUtils {
  /// Verifica si una cadena es nula o vacía.
  static bool isNullOrEmpty(String? value) => value == null || value.isEmpty;

  /// Capitaliza la primera letra.
  static String capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }

  /// Elimina espacios en blanco al inicio y final.
  static String? trim(String? value) => value?.trim();
}

class CollectionUtils {
  /// Agrupa elementos por una función clave.
  static Map<K, List<T>> groupBy<T, K>(
    Iterable<T> items,
    K Function(T) keyOf,
  ) {
    final result = <K, List<T>>{};
    for (final item in items) {
      final key = keyOf(item);
      result.putIfAbsent(key, () => []).add(item);
    }
    return result;
  }

  /// Ordena elementos por una función clave de forma ascendente.
  static List<T> sortBy<T, K extends Comparable>(
    List<T> items,
    K Function(T) keyOf,
  ) {
    final sorted = List<T>.from(items);
    sorted.sort((a, b) => keyOf(a).compareTo(keyOf(b)));
    return sorted;
  }
}

/// Resultado genérico para operaciones sincrónicas que pueden fallar.
class Result<T> {
  final T? value;
  final String? error;

  const Result._(this.value, this.error);

  factory Result.success(T value) => Result._(value, null);
  factory Result.failure(String error) => Result._(null, error);

  bool get isSuccess => error == null;
  bool get isFailure => error != null;
}