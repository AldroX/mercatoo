/// Conversores de tipos para Drift/SQLite.
///
/// Se encargan de serializar/deserializar tipos complejos (Money, Decimal, UUID, DateTime)
/// a tipos soportados por SQLite (TEXT, INTEGER, REAL).
library;

import 'package:drift/drift.dart';
import 'package:mercatto/core/money/money.dart';
import 'package:decimal/decimal.dart';

/// Convierte Decimal a String y viceversa, sin pérdida de precisión.
class DecimalConverter extends TypeConverter<Decimal, String> {
  const DecimalConverter();

  @override
  String toSql(Decimal value) => value.toString();

  @override
  Decimal fromSql(String fromDb) => Decimal.parse(fromDb);
}

/// Convierte Money a JSON String y viceversa.
class MoneyConverter extends TypeConverter<Money, String> {
  const MoneyConverter();

  @override
  String toSql(Money value) {
    return '${value.amount.toString()}|${value.currency.code}';
  }

  @override
  Money fromSql(String fromDb) {
    final parts = fromDb.split('|');
    if (parts.length != 2) {
      throw ArgumentError('Invalid money format: $fromDb');
    }
    final amount = Decimal.parse(parts[0]);
    final currency = Currency.fromCode(parts[1]);
    return Money(amount, currency);
  }
}

/// Convierte UUID String.
class UuidConverter extends TypeConverter<String, String> {
  const UuidConverter();

  @override
  String toSql(String value) => value;

  @override
  String fromSql(String fromDb) => fromDb;
}

/// Convierte DateTime a ISO8601 String y viceversa.
class DateTimeConverter extends TypeConverter<DateTime, String> {
  const DateTimeConverter();

  @override
  String toSql(DateTime value) => value.toIso8601String();

  @override
  DateTime fromSql(String fromDb) => DateTime.parse(fromDb);
}