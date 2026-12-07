/// DTO de Ítem de Combo para la capa de datos.
import 'package:decimal/decimal.dart';

class ComboItemDto {
  final String id;
  final String comboId;
  final String productId;
  final String quantity;
  final String costPrice;
  final String? profitMarginPct;
  final String? sellPrice;
  final String isActive;

  const ComboItemDto({
    required this.id,
    required this.comboId,
    required this.productId,
    required this.quantity,
    required this.costPrice,
    this.profitMarginPct,
    this.sellPrice,
    required this.isActive,
  });

  factory ComboItemDto.fromMap(Map<String, dynamic> map) => ComboItemDto(
    id: map['id'] as String,
    comboId: map['combo_id'] as String,
    productId: map['product_id'] as String,
    quantity: map['quantity'] as String,
    costPrice: map['cost_price'] as String,
    profitMarginPct: map['profit_margin_pct'] as String?,
    sellPrice: map['sell_price'] as String?,
    isActive: map['is_active'] as String,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'combo_id': comboId,
    'product_id': productId,
    'quantity': quantity,
    'cost_price': costPrice,
    'profit_margin_pct': profitMarginPct,
    'sell_price': sellPrice,
    'is_active': isActive,
  };
}
