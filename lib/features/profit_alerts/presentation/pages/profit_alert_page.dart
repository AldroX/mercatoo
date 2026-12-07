/// Pantalla de alertas de ganancia mínima.

library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mercatto/features/profit_alerts/domain/entities/profit_alert.dart';
import 'package:mercatto/features/profit_alerts/presentation/providers/profit_alert_providers.dart';

/// Página de alertas de ganancia mínima.
class ProfitAlertPage extends ConsumerWidget {
  const ProfitAlertPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alertas de Ganancia Mínima'),
        centerTitle: true,
      ),
      body: const _ProfitAlertListView(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ref.read(profitAlertNotifierProvider.notifier).loadAlerts();
        },
        child: const Icon(Icons.refresh),
      ),
    );
  }
}

/// Vista de lista de alertas activas.
class _ProfitAlertListView extends ConsumerWidget {
  const _ProfitAlertListView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alertState = ref.watch(profitAlertNotifierProvider);

    return alertState.isLoading
        ? const Center(child: CircularProgressIndicator())
        : alertState.activeAlerts.isEmpty
        ? const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, size: 64, color: Colors.green),
                SizedBox(height: 16),
                Text('No hay alertas de ganancia'),
                SizedBox(height: 8),
                Text('Todos los productos cumplen el margen mínimo'),
              ],
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: alertState.activeAlerts.length,
            itemBuilder: (context, index) {
              final alert = alertState.activeAlerts[index];
              return _ProfitAlertCard(alert: alert);
            },
          );
  }
}

/// Tarjeta de alerta de ganancia.
class _ProfitAlertCard extends ConsumerWidget {
  final ProfitAlert alert;

  const _ProfitAlertCard({required this.alert});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        alert.productName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Producto: ${alert.productId}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      if (alert.comboId != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Combo: ${alert.comboName ?? alert.comboId}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red.shade100,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'ALERTA',
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Detectado: ${alert.detectedAt.day}/${alert.detectedAt.month}/${alert.detectedAt.year}',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _MarginInfoBox(
                    label: 'Margen Actual',
                    value: '${alert.currentMarginPct.toStringAsFixed(1)}%',
                    color: Colors.orange,
                  ),
                ),
                Expanded(
                  child: _MarginInfoBox(
                    label: 'Margen Mínimo',
                    value: '${alert.minMarginPct.toStringAsFixed(1)}%',
                    color: Colors.green,
                  ),
                ),
                Expanded(
                  child: _MarginInfoBox(
                    label: 'Déficit',
                    value: '${alert.shortfallPct.abs().toStringAsFixed(1)}%',
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  ref.read(resolveProfitAlertProvider).call(alert.id);
                  ref.read(profitAlertNotifierProvider.notifier).loadAlerts();
                },
                icon: const Icon(Icons.check),
                label: const Text('Marcar como resuelto'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Caja de información de margen.
class _MarginInfoBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MarginInfoBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
