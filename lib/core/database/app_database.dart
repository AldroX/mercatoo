/// Instancia única de la base de datos Drift/SQLite.
///
/// Es la fuente de verdad local (offline-first).
library;

import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:mercatto/core/database/migrations/migration_v1.dart';

class AppDatabase {
  final QueryExecutor _executor;

  AppDatabase(this._executor);

  /// Abre la base de datos en el directorio privado de la aplicación.
  static Future<AppDatabase> open({String? path}) async {
    final dbPath = path ?? await _defaultDbPath();
    final nativeDb = NativeDatabase(File(dbPath));
    return AppDatabase(nativeDb);
  }

  static Future<String> _defaultDbPath() async {
    final dir = await getApplicationDocumentsDirectory();
    return p.join(dir.path, 'mercatto.db');
  }

  /// Número de esquema para migraciones.
  int get schemaVersion => MigrationV1.schemaVersion;

  /// Cierra la base de datos.
  Future<void> close() async {
    // NativeDatabase is closed when the object is garbage collected
  }

  /// Ejecutor de consultas para uso directo con Drift.
  QueryExecutor get executor => _executor;
}