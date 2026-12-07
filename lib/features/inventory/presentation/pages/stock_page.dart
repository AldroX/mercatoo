/// Pantalla de gestión de inventario y stock por producto.

library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:decimal/decimal.dart';
import 'package:mercatto/features/inventory/domain/entities/stock.dart';
import 'package:mercatto/features/inventory/domain/entities/stock_movement.dart';
import 'package:mercatto/features/inventory/presentation/providers/stock_providers.dart';

/// Página principal de inventario.
class StockPage extends ConsumerWidget {
  const StockPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Inventario y Stock'),
          centerTitle: true,
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.inventory), text: 'Stock'),
              Tab(icon: Icon(Icons.history), text: 'Movimientos'),
              Tab(icon: Icon(Icons.edit), text: 'Ajustar'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            StockListView(),
            MovementsListView(),
            AdjustStockView(),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            // Refrescar stock
          },
          child: const Icon(Icons.refresh),
        ),
      ),
    );
  }
}

/// Vista de lista de stock.
class StockListView extends ConsumerWidget {
  const StockListView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stockState = ref.watch(stockNotifierProvider);

    return stockState.isLoading
        ? const Center(child: CircularProgressIndicator())
        : stockState.stockItems.isEmpty
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.inventory, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('No hay stock registrado'),
                    SizedBox(height: 8),
                    Text('Agrega productos al inventario'),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: stockState.stockItems.length,
                itemBuilder: (context, index) {
                  final item = stockState.stockItems[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: Icon(
                        item.quantity <= Decimal.parse('10') ? Icons.warning : Icons.inventory,
                        color: item.quantity <= Decimal.parse('10') ? Colors.orange : Colors.grey,
                      ),
                      title: Text('Producto: ${item.productId}'),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Cantidad: ${item.quantity} ${item.unit}'),
                          Text('Última actualización: ${item.lastUpdated.day}/${item.lastUpdated.month}/${item.lastUpdated.year}'),
                        ],
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => StockDetailPage(productId: item.productId),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
  }
}

/// Vista de movimientos de inventario.
class MovementsListView extends ConsumerWidget {
  const MovementsListView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Simplificado - mostrar todos los movimientos
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text('Movimientos de inventario'),
          SizedBox(height: 8),
          Text('Registra movimientos para ver el historial'),
        ],
      ),
    );
  }
}

/// Vista de ajuste de inventario.
class AdjustStockView extends ConsumerStatefulWidget {
  const AdjustStockView();

  @override
  ConsumerState<AdjustStockView> createState() => _AdjustStockViewState();
}

class _AdjustStockViewState extends ConsumerState<AdjustStockView> {
  final _formKey = GlobalKey<FormState>();
  final _productIdController = TextEditingController();
  final _quantityController = TextEditingController();
  final _reasonController = TextEditingController();
  final _referenceIdController = TextEditingController();

  @override
  void dispose() {
    _productIdController.dispose();
    _quantityController.dispose();
    _reasonController.dispose();
    _referenceIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Ajuste de Inventario',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _productIdController,
            decoration: const InputDecoration(
              labelText: 'ID del Producto',
              border: OutlineInputBorder(),
            ),
            validator: (value) =>
                value == null || value.isEmpty ? 'Ingrese un ID' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _quantityController,
            decoration: const InputDecoration(
              labelText: 'Nueva Cantidad',
              hintText: '0',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) return 'Ingrese una cantidad';
              final parsed = Decimal.tryParse(value.trim());
              if (parsed == null || parsed < Decimal.zero) {
                return 'Ingrese una cantidad válida';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _reasonController,
            decoration: const InputDecoration(
              labelText: 'Razón del ajuste',
              hintText: 'Ej: conteo físico, pérdida, etc.',
              border: OutlineInputBorder(),
            ),
            validator: (value) =>
                value == null || value.isEmpty ? 'Ingrese una razón' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _referenceIdController,
            decoration: const InputDecoration(
              labelText: 'ID de referencia (opcional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  final adjustStock = ref.read(adjustStockProvider);
                  final result = await adjustStock.call(
                    _productIdController.text.trim(),
                    Decimal.parse(_quantityController.text.trim()),
                    _reasonController.text.trim(),
                    _referenceIdController.text.trim().isEmpty
                        ? null
                        : _referenceIdController.text.trim(),
                  );

                  result.fold(
                    (failure) => ScaffoldMessenger.of(context)
                        .showSnackBar(
                          SnackBar(content: Text(failure.message)),
                        ),
                    (stock) => ScaffoldMessenger.of(context)
                        .showSnackBar(
                          SnackBar(
                            content: Text('Stock ajustado: ${stock.quantity} ${stock.unit}'),
                          ),
                        ),
                  );

                  if (mounted) {
                    _productIdController.clear();
                    _quantityController.clear();
                    _reasonController.clear();
                    _referenceIdController.clear();
                  }
                }
              },
              icon: const Icon(Icons.save),
              label: const Text('Aplicar Ajuste'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Página de detalle de stock por producto.
class StockDetailPage extends ConsumerWidget {
  final String productId;

  const StockDetailPage({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stockAsync = ref.watch(FutureProvider<Stock?>((ref) async {
      final repo = ref.read(stockRepositoryProvider);
      return await repo.getStockByProduct(productId);
    }));

    final movementsAsync = ref.watch(FutureProvider<List<StockMovement>>((ref) async {
      final repo = ref.read(stockRepositoryProvider);
      return await repo.getMovementsByProduct(productId);
    }));

    return Scaffold(
      appBar: AppBar(
        title: Text('Stock: $productId'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Stock actual
          stockAsync.when(
            data: (stock) {
              if (stock == null) {
                return const Center(child: Text('Sin stock registrado'));
              }
              return Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Producto: $productId',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Cantidad actual: ${stock.quantity} ${stock.unit}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue),
                      ),
                      const SizedBox(height: 8),
                      Text('Última actualización: ${stock.lastUpdated.day}/${stock.lastUpdated.month}/${stock.lastUpdated.year}'),
                    ],
                  ),
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(child: Text('Error: $error')),
          ),

          // Movimientos del producto
          Expanded(
            child: movementsAsync.when(
              data: (movements) {
                if (movements.isEmpty) {
                  return const Center(child: Text('Sin movimientos registrados'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: movements.length,
                  itemBuilder: (context, index) {
                    final m = movements[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: m.type == MovementType.entry ? Colors.green : Colors.red,
                          child: Text(m.type.shortLabel, style: const TextStyle(color: Colors.white, fontSize: 10)),
                        ),
                        title: Text('${m.type.label} - ${m.quantity} ${m.productId == productId ? '' : m.productId}'),
                        subtitle: Text(
                          '${m.date.day}/${m.date.month}/${m.date.year} ${m.reference ?? ''}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: m.notes != null ? Text(m.notes!, style: const TextStyle(fontSize: 11, color: Colors.grey)) : null,
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(child: Text('Error: $error')),
            ),
          ),
        ],
      ),
    );
  }
}
