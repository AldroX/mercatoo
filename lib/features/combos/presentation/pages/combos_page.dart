/// Pantalla de configuración de combos con ganancia por producto.

library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:decimal/decimal.dart';
import 'package:mercatto/features/combos/domain/entities/combo.dart';
import 'package:mercatto/features/combos/domain/entities/combo_item.dart';
import 'package:mercatto/features/combos/domain/repositories/combo_repository.dart';
import 'package:mercatto/features/combos/domain/usecases/usecases.dart';
import 'package:mercatto/features/combos/presentation/providers/combos_providers.dart';

/// Página de configuración de combos.
class CombosPage extends ConsumerWidget {
  const CombosPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Combos de Productos'),
        centerTitle: true,
      ),
      body: const _CombosListView(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ComboFormPage()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// Vista de lista de combos.
class _CombosListView extends ConsumerWidget {
  const _CombosListView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final combosState = ref.watch(combosNotifierProvider);

    return combosState.isLoading
        ? const Center(child: CircularProgressIndicator())
        : combosState.combos.isEmpty
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.local_mall, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('No hay combos creados'),
                    SizedBox(height: 8),
                    Text('Crea tu primer combo para comenzar'),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: combosState.combos.length,
                itemBuilder: (context, index) {
                  final combo = combosState.combos[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const Icon(Icons.local_mall),
                      title: Text(combo.name),
                      subtitle: Text(
                        'Ganancia por defecto: ${combo.defaultProfitMarginPct.toStringAsFixed(1)}%',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ComboDetailPage(comboId: combo.id),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
  }
}

/// Página de formulario para crear/editar combo.
class ComboFormPage extends ConsumerStatefulWidget {
  final Combo? combo;

  const ComboFormPage({super.key, this.combo});

  @override
  ConsumerState<ComboFormPage> createState() => _ComboFormPageState();
}

class _ComboFormPageState extends ConsumerState<ComboFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _defaultMarginController = TextEditingController(text: '0');

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _defaultMarginController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.combo != null) {
      _nameController.text = widget.combo!.name;
      _descriptionController.text = widget.combo!.description ?? '';
      _defaultMarginController.text =
          widget.combo!.defaultProfitMarginPct.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.combo == null ? 'Nuevo Combo' : 'Editar Combo'),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nombre del combo',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value == null || value.isEmpty ? 'Ingrese un nombre' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _defaultMarginController,
              decoration: const InputDecoration(
                labelText: 'Ganancia por defecto (%)',
                hintText: '0',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) return '0';
                final parsed = Decimal.tryParse(value.trim());
                if (parsed == null) {
                  return 'Ingrese un valor válido';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    final combo = Combo(
                      id: widget.combo?.id ??
                          DateTime.now().millisecondsSinceEpoch.toString(),
                      name: _nameController.text,
                      description: _descriptionController.text.isEmpty
                          ? null
                          : _descriptionController.text,
                      defaultProfitMarginPct: Decimal.parse(
                        _defaultMarginController.text.trim(),
                      ),
                      isActive: true,
                      createdAt: widget.combo?.createdAt ?? DateTime.now(),
                      updatedAt: DateTime.now(),
                    );

                    final createCombo = CreateCombo(ref.read(comboRepositoryProvider));
                    final result = await createCombo.call(combo);

                    result.fold(
                      (failure) => ScaffoldMessenger.of(context)
                          .showSnackBar(
                            SnackBar(content: Text(failure.message)),
                          ),
                      (id) => ScaffoldMessenger.of(context)
                          .showSnackBar(
                            SnackBar(
                              content: Text('Combo guardado: $id'),
                            ),
                          ),
                    );

                    if (mounted) {
                      Navigator.of(context).pop();
                    }
                  }
                },
                icon: const Icon(Icons.save),
                label: const Text('Guardar Combo'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Página de detalle de combo con ítems y configuración de ganancias.
class ComboDetailPage extends ConsumerStatefulWidget {
  final String comboId;

  const ComboDetailPage({super.key, required this.comboId});

  @override
  ConsumerState<ComboDetailPage> createState() => _ComboDetailPageState();
}

class _ComboDetailPageState extends ConsumerState<ComboDetailPage> {
  @override
  Widget build(BuildContext context) {
    final comboAsync = ref.watch(FutureProvider<Combo?>((ref) async {
      final repo = ref.read(comboRepositoryProvider);
      return await repo.getComboById(widget.comboId);
    }));

    return comboAsync.when(
      data: (combo) {
        if (combo == null) return const Text('Combo no encontrado');
        return _ComboDetailView(combo: combo);
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text('Error: $error'),
          ],
        ),
      ),
    );
  }
}

/// Vista de detalle de combo.
class _ComboDetailView extends ConsumerWidget {
  final Combo combo;

  const _ComboDetailView({required this.combo});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalsAsync = ref.watch(comboTotalsProvider(combo.id));

    return totalsAsync.when(
      data: (result) => _ComboDetailContent(
        combo: combo,
        result: result,
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Text('Error: $error'),
      ),
    );
  }
}

/// Contenido del detalle de combo.
class _ComboDetailContent extends StatelessWidget {
  final Combo combo;
  final ComboCalculationResult result;

  const _ComboDetailContent({
    required this.combo,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Resumen del combo
        Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  combo.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                if (combo.description != null)
                  Text(combo.description!),
                const SizedBox(height: 16),
                Divider(),
                _SummaryRow(
                  label: 'Costo Total',
                  value: '${result.totalCost.toStringAsFixed(2)}',
                  isHighlight: false,
                ),
                _SummaryRow(
                  label: 'Precio de Venta Total',
                  value: '${result.totalSellPrice.toStringAsFixed(2)}',
                  isHighlight: false,
                ),
                _SummaryRow(
                  label: 'Ganancia Total',
                  value: '${result.totalProfit.toStringAsFixed(2)}',
                  isHighlight: true,
                ),
                _SummaryRow(
                  label: 'Margen General',
                  value: '${result.overallProfitMarginPct.toStringAsFixed(1)}%',
                  isHighlight: true,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ComboEditMarginPage(comboId: combo.id),
                        ),
                      );
                    },
                    icon: const Icon(Icons.percent),
                    label: const Text('Configurar Ganancia por Defecto'),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Ítems del combo
        Expanded(
          child: result.items.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shopping_basket, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No hay productos en este combo'),
                      SizedBox(height: 8),
                      Text('Agrega productos al combo'),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: result.items.length,
                  itemBuilder: (context, index) {
                    final item = result.items[index];
                    final sellPrice =
                        item.calculateSellPrice(combo.defaultProfitMarginPct);
                    final profit =
                        item.calculateProfit(combo.defaultProfitMarginPct);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: const Icon(Icons.inventory),
                        title: Text('Producto: ${item.productId}'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Cantidad: ${item.quantity} × Costo: ${item.costPrice.toStringAsFixed(2)}',
                            ),
                            Text(
                              'Precio venta: ${sellPrice.toStringAsFixed(2)} | Ganancia: ${profit.toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            Text(
                              'Ganancia específica: ${item.profitMarginPct?.toStringAsFixed(1) ?? 'Usa por defecto'}%',
                            ),
                          ],
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ComboItemDetailPage(
                                comboId: combo.id,
                                itemId: item.id,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// Fila de resumen.
class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isHighlight;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isHighlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: isHighlight ? Colors.green.shade700 : Colors.black87,
              fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              color: isHighlight ? Colors.green.shade700 : Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// Página de formulario para ítem de combo.
class ComboItemFormPage extends ConsumerStatefulWidget {
  final String comboId;

  const ComboItemFormPage({super.key, required this.comboId});

  @override
  ConsumerState<ComboItemFormPage> createState() => _ComboItemFormPageState();
}

class _ComboItemFormPageState extends ConsumerState<ComboItemFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _productIdController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _costPriceController = TextEditingController();
  final _profitMarginController = TextEditingController(text: '0');

  @override
  void dispose() {
    _productIdController.dispose();
    _quantityController.dispose();
    _costPriceController.dispose();
    _profitMarginController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agregar Producto al Combo'),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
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
                labelText: 'Cantidad',
                hintText: '1',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) return 'Ingrese cantidad';
                final parsed = Decimal.tryParse(value.trim());
                if (parsed == null || parsed <= Decimal.zero) {
                  return 'Ingrese una cantidad válida';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _costPriceController,
              decoration: const InputDecoration(
                labelText: 'Costo Unitario',
                hintText: '0.00',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) return 'Ingrese un costo';
                final parsed = Decimal.tryParse(value.trim());
                if (parsed == null || parsed <= Decimal.zero) {
                  return 'Ingrese un costo válido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _profitMarginController,
              decoration: const InputDecoration(
                labelText: 'Ganancia Específica (%)',
                hintText: '0 (usa la del combo)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    final item = ComboItem(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      comboId: widget.comboId,
                      productId: _productIdController.text,
                      quantity: Decimal.parse(_quantityController.text.trim()),
                      costPrice: Decimal.parse(_costPriceController.text.trim()),
                      profitMarginPct: _profitMarginController.text.isNotEmpty
                          ? Decimal.parse(_profitMarginController.text.trim())
                          : null,
                      isActive: true,
                    );

                    final addItem = AddComboItem(ref.read(comboRepositoryProvider));
                    final result = await addItem.call(item);

                    result.fold(
                      (failure) => ScaffoldMessenger.of(context)
                          .showSnackBar(
                            SnackBar(content: Text(failure.message)),
                          ),
                      (id) => ScaffoldMessenger.of(context)
                          .showSnackBar(
                            SnackBar(content: Text('Ítem agregado: $id')),
                          ),
                    );

                    if (mounted) {
                      Navigator.of(context).pop();
                    }
                  }
                },
                icon: const Icon(Icons.save),
                label: const Text('Agregar Ítem'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Página de detalle de ítem de combo.
class ComboItemDetailPage extends ConsumerWidget {
  final String comboId;
  final String itemId;

  const ComboItemDetailPage({
    super.key,
    required this.comboId,
    required this.itemId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const ComboEditMarginPage(comboId: '');
  }
}

/// Página para editar la ganancia por defecto del combo.
class ComboEditMarginPage extends ConsumerStatefulWidget {
  final String comboId;

  const ComboEditMarginPage({super.key, required this.comboId});

  @override
  ConsumerState<ComboEditMarginPage> createState() => _ComboEditMarginPageState();
}

class _ComboEditMarginPageState extends ConsumerState<ComboEditMarginPage> {
  final _marginController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _marginController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final comboAsync = ref.watch(FutureProvider<Combo?>((ref) async {
      final repo = ref.read(comboRepositoryProvider);
      return await repo.getComboById(widget.comboId);
    }));

    return comboAsync.when(
      data: (combo) {
        if (combo == null) return const Text('Combo no encontrado');
        _marginController.text = combo.defaultProfitMarginPct.toString();
        return Scaffold(
          appBar: AppBar(
            title: const Text('Ganancia por Defecto'),
            centerTitle: true,
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Configura la ganancia por defecto que se aplicará a todos los productos del combo que no tengan una ganancia específica.',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _marginController,
                  decoration: const InputDecoration(
                    labelText: 'Ganancia por defecto (%)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) return '0';
                    final parsed = Decimal.tryParse(value.trim());
                    if (parsed == null) {
                      return 'Ingrese un valor válido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        final setMargin = SetComboDefaultProfitMargin(ref.read(comboRepositoryProvider));
                        final result = await setMargin.call(
                          widget.comboId,
                          Decimal.parse(_marginController.text.trim()),
                        );

                        result.fold(
                          (failure) => ScaffoldMessenger.of(context)
                              .showSnackBar(
                                SnackBar(content: Text(failure.message)),
                              ),
                          (_) => ScaffoldMessenger.of(context)
                              .showSnackBar(
                                const SnackBar(
                                  content: Text('Ganancia actualizada'),
                                ),
                              ),
                        );

                        if (mounted) {
                          Navigator.of(context).pop();
                        }
                      }
                    },
                    icon: const Icon(Icons.save),
                    label: const Text('Guardar Ganancia'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('Error: $error')),
    );
  }
}
