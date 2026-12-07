/// Configuración de rutas de la aplicación con GoRouter.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mercatto/features/combos/presentation/pages/combos_page.dart';
import 'package:mercatto/features/exchange_rates/presentation/pages/exchange_rates_page.dart';
import 'package:mercatto/features/inventory/presentation/pages/stock_page.dart';
import 'package:mercatto/features/product_cost_base/presentation/pages/product_cost_base_page.dart';
import 'package:mercatto/features/profit_alerts/presentation/pages/profit_alert_page.dart';
import 'package:mercatto/features/suppliers/presentation/pages/suppliers_page.dart';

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
        builder: (context, state) => const ExchangeRatesPage(),
      ),
      GoRoute(
        path: '/combos',
        name: 'combos',
        builder: (context, state) => const CombosPage(),
      ),
      GoRoute(
        path: '/stock',
        name: 'stock',
        builder: (context, state) => const StockPage(),
      ),
      GoRoute(
        path: '/product-cost-base/:productId',
        name: 'productCostBase',
        builder: (context, state) => ProductCostBasePage(
          productId: state.pathParameters['productId']!,
          productName: state.uri.queryParameters['productName'] ?? 'Producto',
        ),
      ),
      GoRoute(
        path: '/profit-alerts',
        name: 'profitAlerts',
        builder: (context, state) => const ProfitAlertPage(),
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