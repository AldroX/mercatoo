/// Mapper entre ComboItemDto y ComboItem.

library;

import 'package:decimal/decimal.dart';

import 'package:mercatto/features/combos/data/dto/combo_item_dto.dart';
import 'package:mercatto/features/combos/domain/entities/combo_item.dart';

class ComboItemMapper {
  static ComboItem toDomain(ComboItemDto dto) => ComboItem(
    id: dto.id,
    comboId: dto.comboId,
    productId: dto.productId,
    quantity: Decimal.parse(dto.quantity),
    costPrice: Decimal.parse(dto.costPrice),
    profitMarginPct: dto.profitMarginPct != null
        ? Decimal.parse(dto.profitMarginPct!)
        : null,
    sellPrice: dto.sellPrice != null ? Decimal.parse(dto.sellPrice!) : null,
    isActive: dto.isActive == '1',
  );

  static ComboItemDto toDto(ComboItem domain) => ComboItemDto(
    id: domain.id,
    comboId: domain.comboId,
    productId: domain.productId,
    quantity: domain.quantity.toString(),
    costPrice: domain.costPrice.toString(),
    profitMarginPct: domain.profitMarginPct?.toString(),
    sellPrice: domain.sellPrice?.toString(),
    isActive: domain.isActive ? '1' : '0',
  );
}
