/// Inicialización global de la aplicación.
///
/// Configura Drift, secure storage, logging, manejo de errores y proveedores globales.
library;

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Inicializa todos los servicios globales de la aplicación.
///
/// Debe llamarse antes de runApp().
Future<void> bootstrap() async {
  // Configurar logging
  if (!kReleaseMode) {
    debugPrint('🚀 Mercatto bootstrap iniciado');
  }

  if (!kReleaseMode) {
    debugPrint('✅ Mercatto bootstrap completado');
  }
}

/// Obtiene la ruta de la base de datos según la plataforma.
Future<String> getDatabasePath() async {
  if (Platform.isAndroid || Platform.isIOS) {
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/mercatto.db';
  }
  return 'mercatto.db';
}