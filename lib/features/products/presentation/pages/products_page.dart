/// Pantalla de catálogo de productos con búsqueda y filtro por categoría.

library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:decimal/decimal.dart';
import 'package:mercatto/features/products/domain/entities/category.dart';
import 'package:mercatto/features/products/domain/entities/product.dart';
import 'package:mercatto/features/products/presentation/providers/products_providers.dart';

/// Pantalla del catálogo de productos.
class ProductsPage extends ConsumerWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Cargar categorías al iniciar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(categoriesNotifierProvider.notifier).load();
      ref.read(productsNotifierProvider.notifier).load();
    });

    final productsState = ref.watch(productsNotifierProvider);
    final categoriesState = ref.watch(categoriesNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo de Productos'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Barra de búsqueda
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Buscar productos...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                ref
                    .read(productsNotifierProvider.notifier)
                    .load(query: value.isEmpty ? null : value);
              },
            ),
          ),

          // Selector de categoría
          if (categoriesState.isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (categoriesState.categories.isNotEmpty)
            _buildCategorySelector(categoriesState.categories),

          // Lista de productos
          Expanded(child: _buildProductsList(context, ref, productsState)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const ProductFormPage())),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildCategorySelector(List<Category> categories) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return const ChoiceChip(label: Text('Todas'), selected: true);
          }
          final category = categories[index - 1];
          return ChoiceChip(
            label: Text(category.name),
            selected: false,
            onSelected: (_) {},
          );
        },
      ),
    );
  }

  Widget _buildProductsList(
    BuildContext context,
    WidgetRef ref,
    ProductsState state,
  ) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(state.error!),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () =>
                  ref.read(productsNotifierProvider.notifier).load(),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (state.products.isEmpty) {
      return const Center(child: Text('No hay productos'));
    }

    return ListView.builder(
      itemCount: state.products.length,
      itemBuilder: (context, index) {
        final product = state.products[index];
        return ListTile(
          leading: const Icon(Icons.inventory, size: 40, color: Colors.grey),
          title: Text(product.name),
          subtitle: Text(
            'Categoría: ${product.categoryId ?? 'Sin categoría'}',
            style: const TextStyle(fontSize: 12),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ProductDetailPage(productId: product.id),
              ),
            );
          },
        );
      },
    );
  }
}

/// Pantalla de detalle de producto.
class ProductDetailPage extends ConsumerWidget {
  final String productId;

  const ProductDetailPage({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(productByIdProvider(productId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de Producto'),
        centerTitle: true,
      ),
      body: productAsync.when(
        data: (result) => result.fold(
          (failure) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(failure.message),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () =>
                      ref.invalidate(productByIdProvider(productId)),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
          (product) => _buildProductDetail(context, product),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text(error.toString()),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(productByIdProvider(productId)),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Widget _buildProductDetail(BuildContext context, Product product) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.image_not_supported,
                size: 80,
                color: Colors.grey,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(product.name, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.category, size: 16, color: Colors.grey),
              const SizedBox(width: 8),
              Text(
                'Categoría: ${product.categoryId ?? 'Sin categoría'}',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.straighten, size: 16, color: Colors.grey),
              const SizedBox(width: 8),
              Text(
                'Unidad: ${product.unitId}',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.inventory, size: 16, color: Colors.grey),
              const SizedBox(width: 8),
              Text(
                'Stock mínimo: ${product.stockMin}',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (product.minProfitPct != null)
            Row(
              children: [
                const Icon(Icons.percent, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  'Ganancia mínima: ${product.minProfitPct}%',
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ProductFormPage(product: product),
                ),
              ),
              icon: const Icon(Icons.edit),
              label: const Text('Editar Producto'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pantalla de formulario para crear/editar producto.
class ProductFormPage extends ConsumerStatefulWidget {
  final Product? product;

  const ProductFormPage({super.key, this.product});

  @override
  ConsumerState<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends ConsumerState<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _stockMinController;
  late TextEditingController _unitController;
  late TextEditingController _minProfitController;

  String? _selectedCategoryId;
  List<Category> _categories = [];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name ?? '');
    _stockMinController = TextEditingController(
      text: widget.product?.stockMin.toString() ?? '',
    );
    _unitController = TextEditingController(text: widget.product?.unitId ?? '');
    _minProfitController = TextEditingController(
      text: widget.product?.minProfitPct?.toString() ?? '',
    );
    _selectedCategoryId = widget.product?.categoryId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(categoriesNotifierProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _stockMinController.dispose();
    _unitController.dispose();
    _minProfitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesState = ref.watch(categoriesNotifierProvider);
    final productsState = ref.watch(productsNotifierProvider);

    if (!categoriesState.isLoading) {
      _categories = categoriesState.categories;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.product == null ? 'Nuevo Producto' : 'Editar Producto',
        ),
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
                labelText: 'Nombre del producto',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Ingrese un nombre' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Categoría',
                border: OutlineInputBorder(),
              ),
              initialValue: _selectedCategoryId,
              items: [
                const DropdownMenuItem<String>(
                  value: null,
                  child: Text('Sin categoría'),
                ),
                ..._categories.map(
                  (c) => DropdownMenuItem<String>(
                    value: c.id,
                    child: Text(c.name),
                  ),
                ),
              ],
              onChanged: (value) => setState(() => _selectedCategoryId = value),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _unitController,
              decoration: const InputDecoration(
                labelText: 'Unidad (ej. und, kg, g)',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Ingrese una unidad' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _stockMinController,
              decoration: const InputDecoration(
                labelText: 'Stock mínimo',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Ingrese stock mínimo';
                }
                final parsed = Decimal.tryParse(value);
                if (parsed == null || parsed < Decimal.zero) {
                  return 'Ingrese un stock válido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _minProfitController,
              decoration: const InputDecoration(
                labelText: 'Ganancia mínima %',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return null;
                }
                final parsed = Decimal.tryParse(value);
                if (parsed == null || parsed < Decimal.zero) {
                  return 'Ingrese una ganancia válida';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: productsState.isLoading
                    ? null
                    : () async {
                        if (_formKey.currentState!.validate()) {
                          final product = Product(
                            id:
                                widget.product?.id ??
                                DateTime.now().millisecondsSinceEpoch
                                    .toString(),
                            name: _nameController.text,
                            categoryId: _selectedCategoryId,
                            unitId: _unitController.text,
                            isBasic: true,
                            stockMin: Decimal.parse(
                              _stockMinController.text.trim(),
                            ),
                            minProfitPct: _minProfitController.text.isNotEmpty
                                ? Decimal.tryParse(
                                    _minProfitController.text.trim(),
                                  )
                                : null,
                          );

                          final result = widget.product == null
                              ? await ref
                                    .read(createProductProvider)
                                    .call(product)
                              : await ref
                                    .read(updateProductProvider)
                                    .call(product);

                          result.fold(
                            (failure) =>
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(failure.message),
                                    backgroundColor: Colors.red,
                                  ),
                                ),
                            (_) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Producto guardado'),
                                ),
                              );
                              Navigator.of(context).pop();
                            },
                          );
                        }
                      },
                child: productsState.isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Guardar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
