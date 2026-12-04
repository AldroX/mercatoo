/// Widget raíz de la aplicación.
///
/// Configura MaterialApp.router con tema, router y proveedores globales.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mercatto/app/router/app_router.dart';
import 'package:mercatto/app/theme/app_theme.dart';

/// Widget principal de la aplicación.
class MercattoApp extends ConsumerWidget {
  const MercattoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Mercatto',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}