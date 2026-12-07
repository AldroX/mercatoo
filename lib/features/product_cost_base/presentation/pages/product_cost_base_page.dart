/// Pantalla de configuración de costo base de producto.

library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:decimal/decimal.dart';
import 'package:mercatto/features/product_cost_base/domain/entities/product_cost_configuration.dart';
import 'package:mercatto/features/product_cost_base/domain/usecases/usecases.dart';
import 'package:mercatto/features/product_cost_base/presentation/providers/product_cost_base_providers.dart';

/// Página de configuración de costo base por producto.
class ProductCostBasePage extends ConsumerWidget {
  final String productId;
  final String productName;

  const ProductCostBasePage({
    super.key,
    required this.productId,
    required this.productName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Costo Base - $productName'),
        centerTitle: true,
      ),
      body: _CostBaseForm(productId: productId),
    );
  }
}

/// Formulario de configuración de costo base.
class _CostBaseForm extends ConsumerStatefulWidget {
  final String productId;

  const _CostBaseForm({required this.productId});

  @override
  ConsumerState<_CostBaseForm> createState() => _CostBaseFormState();
}

class _CostBaseFormState extends ConsumerState<_CostBaseForm> {
  final _formKey = GlobalKey<FormState>();
  final _manualCostController = TextEditingController();
  final _supplierIdController = TextEditingController();

  CostSelectionCriteria _selectedCriteria = CostSelectionCriteria.manual;

  @override
  void dispose() {
    _manualCostController.dispose();
    _supplierIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Configurar Costo Base',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Text(
            'Seleccione cómo se determinará el costo base de este producto para cálculos de margen y rentabilidad.',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 24),

          // Criterio de selección
          const Text(
            'Criterio de selección',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          ...CostSelectionCriteria.values.map((criteria) {
            return ListTile(
              leading: Radio<CostSelectionCriteria>(
                value: criteria,
                groupValue: _selectedCriteria,
                onChanged: (value) {
                  setState(() => _selectedCriteria = value!);
                  if (value == CostSelectionCriteria.manual) {
                    _manualCostController.clear();
                    _supplierIdController.clear();
                  }
                },
              ),
              title: Text(criteria.label),
              subtitle: Text(criteria.description, style: const TextStyle(fontSize: 12)),
            );
          }).toList(growable: false),
          const SizedBox(height: 24),

          // Costo manual (solo si es manual)
          if (_selectedCriteria == CostSelectionCriteria.manual) ...[
            TextFormField(
              controller: _manualCostController,
              decoration: const InputDecoration(
                labelText: 'Costo base manual',
                hintText: '0.00',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _supplierIdController,
              decoration: const InputDecoration(
                labelText: 'Proveedor de referencia (opcional)',
                hintText: 'ID del proveedor',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Botón guardar
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  final selectCriteria = ref.read(selectProductPriceCriteriaProvider);
                  final result = await selectCriteria.call(
                    widget.productId,
                    _selectedCriteria,
                    manualCostPrice: _manualCostController.text.isNotEmpty
                        ? Decimal.parse(_manualCostController.text.trim())
                        : null,
                    referenceSupplierId: _supplierIdController.text.isNotEmpty
                        ? _supplierIdController.text.trim()
                        : null,
                  );

                  result.fold(
                    (failure) => ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(failure.message))),
                    (_) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Criterio guardado')),
                      );
                      if (mounted) Navigator.of(context).pop();
                    },
                  );
                }
              },
              icon: const Icon(Icons.save),
              label: const Text('Guardar Criterio'),
            ),
          ),
          const SizedBox(height: 24),

          // Botón calcular costo base actual
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                final calculateCost = ref.read(calculateProductBaseCostProvider);
                final result = await calculateCost.call(widget.productId);
                result.fold(
                  (failure) => ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(failure.message))),
                  (baseCost) => ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(
                    content: Text('Costo base: ${baseCost.baseCostPrice.toStringAsFixed(2)}'),
                  )),
                );
              },
              icon: const Icon(Icons.calculate),
              label: const Text('Calcular Costo Base Actual'),
            ),
          ),
        ],
      ),
    );
  }
}
