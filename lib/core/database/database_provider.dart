/// Proveedor de la base de datos para Riverpod.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mercatto/core/database/app_database.dart';

/// Instancia de la base de datos.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError(
    'appDatabaseProvider debe sobrescribirse en el bootstrap de la app '
    'con una instancia real de AppDatabase.',
  );
});

/// Futuro de inicialización de la base de datos.
final databaseFutureProvider = FutureProvider<AppDatabase>((ref) async {
  final db = await AppDatabase.open();
  ref.onDispose(() => db.close());
  return db;
});