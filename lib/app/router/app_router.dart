/// Configuración de rutas de la aplicación con GoRouter.
///
/// Define todas las rutas de navegación de la aplicación.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Proveedor del router de la aplicación.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'dashboard',
        builder: (context, state) => const DashboardPlaceholder(),
      ),
      GoRoute(
        path: '/exchange-rates',
        name: 'exchangeRates',
        builder: (context, state) => const ExchangeRatesPlaceholder(),
      ),
    ],
    errorBuilder: (context, state) => const Scaffold(
      body: Center(child: Text('Ruta no encontrada')),
    ),
  );
});

/// Pantalla de placeholder para el dashboard.
class DashboardPlaceholder extends StatelessWidget {
  const DashboardPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Dashboard - Próximamente')),
    );
  }
}

/// Pantalla de placeholder para tasas de cambio.
class ExchangeRatesPlaceholder extends StatelessWidget {
  const ExchangeRatesPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Tasas de cambio - Próximamente')),
    );
  }
}