/// Proveedores globales de la aplicación.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Proveedor global de tema.
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});

/// Notificador de modo de tema.
class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.light);

  void setThemeMode(ThemeMode mode) => state = mode;
}

/// Proveedor global de configuración de la app.
final appConfigProvider = Provider((ref) {
  return AppConfig();
});

/// Configuración global de la aplicación.
class AppConfig {
  final String appName = 'Mercatto';
  final String appVersion = '0.1.0';
  final bool debugMode = bool.fromEnvironment('dart.vm.product') == false;

  AppConfig();
}