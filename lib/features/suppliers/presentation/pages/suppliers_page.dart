library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:mercatto/features/suppliers/domain/entities/supplier.dart';
import 'package:mercatto/features/suppliers/presentation/providers/suppliers_providers.dart';

/// Pantalla de proveedores: listar, crear y editar.
class SuppliersPage extends ConsumerWidget {
  const SuppliersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(suppliersNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Proveedores'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildSearchBar(ref),
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state.error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline,
                                color: Colors.red, size: 48),
                            const SizedBox(height: 16),
                            Text(state.error!),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () =>
                                  ref.read(suppliersNotifierProvider.notifier).load(),
                              child: const Text('Reintentar'),
                            ),
                          ],
                        ),
                      )
                    : _buildList(context, ref, state.suppliers),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showSupplierForm(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSearchBar(WidgetRef ref) {
    final query = ValueNotifier<String>('');
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        decoration: const InputDecoration(
          labelText: 'Buscar por nombre',
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(),
        ),
        onChanged: (value) => query.value = value,
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    WidgetRef ref,
    List<Supplier> suppliers,
  ) {
    if (suppliers.isEmpty) {
      return const Center(child: Text('No hay proveedores registrados'));
    }

    return ListView.builder(
      itemCount: suppliers.length,
      itemBuilder: (context, index) {
        final supplier = suppliers[index];
        return ListTile(
          leading: CircleAvatar(
            child: Text(supplier.name.isNotEmpty ? supplier.name[0] : '?'),
          ),
          title: Text(supplier.name),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (supplier.contactName != null)
                Text('Contacto: ${supplier.contactName}'),
              if (supplier.phone != null) Text('Tel: ${supplier.phone}'),
            ],
          ),
          trailing: Chip(
            label: Text(supplier.isActive ? 'Activo' : 'Inactivo'),
            color: WidgetStateProperty.resolveWith((states) =>
                supplier.isActive ? Colors.green : Colors.grey),
          ),
          onTap: () => _showSupplierForm(context, ref, supplier: supplier),
        );
      },
    );
  }

  Future<void> _showSupplierForm(
    BuildContext context,
    WidgetRef ref, {
    Supplier? supplier,
  }) async {
    final nameCtrl = TextEditingController(text: supplier?.name ?? '');
    final contactCtrl = TextEditingController(text: supplier?.contactName ?? '');
    final phoneCtrl = TextEditingController(text: supplier?.phone ?? '');
    final emailCtrl = TextEditingController(text: supplier?.email ?? '');
    final addressCtrl = TextEditingController(text: supplier?.address ?? '');
    final notesCtrl = TextEditingController(text: supplier?.notes ?? '');
    final isActive = ValueNotifier<bool>(supplier?.isActive ?? true);

    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(supplier == null ? 'Nuevo Proveedor' : 'Editar Proveedor'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombre del proveedor *',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: contactCtrl,
                decoration: const InputDecoration(
                  labelText: 'Persona de contacto',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneCtrl,
                decoration: const InputDecoration(
                  labelText: 'Teléfono',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: addressCtrl,
                decoration: const InputDecoration(
                  labelText: 'Dirección',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Notas',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              ListTile(
                title: const Text('Activo'),
                trailing: Switch(
                  value: isActive.value,
                  onChanged: (value) => isActive.value = value,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('El nombre es obligatorio')),
                );
                return;
              }

              final now = DateTime.now();
              final newSupplier = Supplier(
                id: supplier?.id ?? const Uuid().v4(),
                name: name,
                contactName: contactCtrl.text.trim().isEmpty
                    ? null
                    : contactCtrl.text.trim(),
                phone: phoneCtrl.text.trim().isEmpty
                    ? null
                    : phoneCtrl.text.trim(),
                email: emailCtrl.text.trim().isEmpty
                    ? null
                    : emailCtrl.text.trim(),
                address: addressCtrl.text.trim().isEmpty
                    ? null
                    : addressCtrl.text.trim(),
                notes: notesCtrl.text.trim().isEmpty
                    ? null
                    : notesCtrl.text.trim(),
                isActive: isActive.value,
                createdAt: supplier?.createdAt ?? now,
              );

              final notifier =
                  ref.read(suppliersNotifierProvider.notifier);
              bool success;
              if (supplier == null) {
                success = await notifier.create(newSupplier);
              } else {
                success = await notifier.update(newSupplier);
              }

              if (success && context.mounted) {
                Navigator.pop(dialogContext);
              }
            },
            child: Text(supplier == null ? 'Crear' : 'Guardar'),
          ),
        ],
      ),
    );
  }
}
