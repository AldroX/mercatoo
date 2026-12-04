/// Pantalla de tasas de cambio con gráfico de evolución histórica.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:mercatto/features/exchange_rates/domain/entities/currency.dart';
import 'package:mercatto/features/exchange_rates/domain/entities/exchange_rate.dart';
import 'package:mercatto/features/exchange_rates/presentation/providers/exchange_rates_providers.dart';

/// Pantalla de tasas de cambio.
class ExchangeRatesPage extends ConsumerWidget {
  const ExchangeRatesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currenciesState = ref.watch(currenciesNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasas de Cambio'),
        centerTitle: true,
      ),
      body: currenciesState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : currenciesState.error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red, size: 48),
                      const SizedBox(height: 16),
                      Text(currenciesState.error!),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () =>
                            ref.read(currenciesNotifierProvider.notifier).load(),
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
          : _buildBody(context, ref, currenciesState.currencies),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    List<CurrencyDomain> currencies,
  ) {
    if (currencies.isEmpty) {
      return const Center(child: Text('No hay monedas disponibles'));
    }

    return Column(
      children: [
        // Selector de moneda
        _buildCurrencySelector(ref, currencies),

        // Gráfico
        Expanded(
          child: _buildChart(ref),
        ),
      ],
    );
  }

  Widget _buildCurrencySelector(
    WidgetRef ref,
    List<CurrencyDomain> currencies,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Text('Moneda: '),
          Expanded(
            child: DropdownButton<String>(
              isExpanded: true,
              value: currencies.first.code,
              items: currencies
                  .map((c) => DropdownMenuItem(
                        value: c.code,
                        child: Text('${c.code} (${c.symbol})'),
                      ))
                  .toList(),
              onChanged: (code) {
                if (code != null) {
                  ref.read(rateHistoryNotifierProvider('CUP|$code').notifier)
                      .load('CUP', code);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(WidgetRef ref) {
    // Por defecto mostramos USD vs CUP
    final historyState = ref.watch(rateHistoryNotifierProvider('CUP|USD'));

    return Padding(
      padding: const EdgeInsets.all(16),
      child: historyState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : historyState.error != null
              ? Center(child: Text(historyState.error!))
              : LineChart(
                  _buildChartData(historyState.history),
                ),
    );
  }

  LineChartData _buildChartData(List<ExchangeRate> history) {
    if (history.isEmpty) {
      return LineChartData(
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        lineBarsData: [],
        borderData: FlBorderData(show: false),
      );
    }

    // Ordenar por fecha ascendente para el gráfico
    final sorted = List<ExchangeRate>.from(history)
      ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));

    final spots = <FlSpot>[];
    for (int i = 0; i < sorted.length; i++) {
      spots.add(FlSpot(i.toDouble(), sorted[i].rate.toDouble()));
    }

    return LineChartData(
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: const Color(0xFF1F6FEB),
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: FlDotData(show: true),
          belowBarData: BarAreaData(
            show: true,
            color: const Color(0xFF1F6FEB).withOpacity(0.3),
          ),
        ),
      ],
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            getTitlesWidget: (value, meta) {
              return Text(value.toStringAsFixed(0), style: const TextStyle(fontSize: 10));
            },
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index >= 0 && index < sorted.length) {
                return Text(
                  '${sorted[index].recordedAt.day}/${sorted[index].recordedAt.month}',
                  style: const TextStyle(fontSize: 8),
                );
              }
              return const Text('');
            },
          ),
        ),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(
        show: true,
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      gridData: FlGridData(show: true, drawVerticalLine: true),
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          getTooltipItems: (touchedSpots) {
            return touchedSpots.map((spot) {
              final index = spot.x.toInt();
              if (index >= 0 && index < sorted.length) {
                return LineTooltipItem(
                  '${sorted[index].rate.toStringAsFixed(2)}\n${sorted[index].recordedAt.day}/${sorted[index].recordedAt.month}',
                  const TextStyle(color: Colors.white),
                );
              }
              return null;
            }).toList();
          },
        ),
      ),
    );
  }
}