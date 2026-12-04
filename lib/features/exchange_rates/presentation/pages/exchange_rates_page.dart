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

        // Tarjetas de tasas compra/venta
        _buildRateCards(ref, currencies.first.code),

        // Gráfico
        Expanded(
          child: _buildChart(ref, currencies.first.code),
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

  Widget _buildRateCards(WidgetRef ref, String currencyCode) {
    final buyState = ref.watch(currentRateNotifierProvider('CUP|$currencyCode'));
    final sellState = ref.watch(currentRateNotifierProvider('$currencyCode|CUP'));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildRateCard(
                  'Compra',
                  buyState,
                  Colors.green,
                  (r) => '1 $currencyCode = ${r?.buyRate.toStringAsFixed(2) ?? '--'} CUP',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildRateCard(
                  'Venta',
                  sellState,
                  Colors.red,
                  (r) => '1 CUP = ${r?.sellRate.toStringAsFixed(2) ?? '--'} $currencyCode',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRateCard(
    String title,
    dynamic state,
    Color color,
    String Function(dynamic) labelBuilder,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          state.isLoading
              ? const CircularProgressIndicator(strokeWidth: 2)
              : state.error != null
                  ? Text(
                      'Error',
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    )
                  : Text(
                      labelBuilder(state.rate),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
          const SizedBox(height: 4),
          if (state.rate != null && !state.isLoading && state.error == null)
            Text(
              'Actualizado: ${_formatTime(state.rate!.recordedAt)}',
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[600],
              ),
            ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:'
        '${dateTime.minute.toString().padLeft(2, '0')}:'
        '${dateTime.second.toString().padLeft(2, '0')}';
  }

  Widget _buildChart(WidgetRef ref, String currencyCode) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Selector de tipo de tasa para el gráfico
          const SizedBox(height: 8),
          Expanded(
            child: _buildRateHistoryChart(ref, currencyCode),
          ),
        ],
      ),
    );
  }

  Widget _buildRateHistoryChart(WidgetRef ref, String currencyCode) {
    final buyHistoryState = ref.watch(rateHistoryNotifierProvider('CUP|$currencyCode'));

    return buyHistoryState.isLoading
        ? const Center(child: CircularProgressIndicator())
        : buyHistoryState.error != null
            ? Center(child: Text(buyHistoryState.error!))
            : LineChart(
                _buildChartData(buyHistoryState.history),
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

    final buySpots = <FlSpot>[];
    final sellSpots = <FlSpot>[];
    for (int i = 0; i < sorted.length; i++) {
      buySpots.add(FlSpot(i.toDouble(), sorted[i].buyRate.toDouble()));
      sellSpots.add(FlSpot(i.toDouble(), sorted[i].sellRate.toDouble()));
    }

    return LineChartData(
      lineBarsData: [
        LineChartBarData(
          spots: buySpots,
          isCurved: true,
          color: Colors.green,
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: FlDotData(show: true),
          belowBarData: BarAreaData(
            show: true,
            color: Colors.green.withOpacity(0.3),
          ),
        ),
        LineChartBarData(
          spots: sellSpots,
          isCurved: true,
          color: Colors.red,
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: FlDotData(show: true),
          belowBarData: BarAreaData(
            show: true,
            color: Colors.red.withOpacity(0.3),
          ),
        ),
      ],
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            getTitlesWidget: (value, meta) {
              return Text(value.toStringAsFixed(2), style: const TextStyle(fontSize: 10));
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
                  'Compra: ${sorted[index].buyRate.toStringAsFixed(2)}\n'
                  'Venta: ${sorted[index].sellRate.toStringAsFixed(2)}\n'
                  '${sorted[index].recordedAt.day}/${sorted[index].recordedAt.month}',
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