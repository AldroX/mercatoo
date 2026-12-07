/// Movimiento de inventario (entrada o salida).

library;

import 'package:decimal/decimal.dart';

class StockMovement {
  final String id;
  final String productId;
  final MovementType type;
  final Decimal quantity;
  final DateTime date;
  final String? reference; // compra, venta, ajuste, etc.
  final String? referenceId;
  final String? notes;

  const StockMovement({
    required this.id,
    required this.productId,
    required this.type,
    required this.quantity,
    required this.date,
    this.reference,
    this.referenceId,
    this.notes,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StockMovement && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Tipo de movimiento de inventario.
enum MovementType {
  entry,   // entrada (compra, devolución, ajuste positivo)
  exit,    // salida (venta, consumo, ajuste negativo)
  adjustment, // ajuste de inventario
}

extension MovementTypeExtension on MovementType {
  String get label {
    switch (this) {
      case MovementType.entry:
        return 'Entrada';
      case MovementType.exit:
        return 'Salida';
      case MovementType.adjustment:
        return 'Ajuste';
    }
  }

  String get shortLabel {
    switch (this) {
      case MovementType.entry:
        return 'ENT';
      case MovementType.exit:
        return 'SAL';
      case MovementType.adjustment:
        return 'AJU';
    }
  }
}
