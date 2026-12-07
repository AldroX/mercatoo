/// Mapper entre ProductDto y Product.
library;

import 'package:decimal/decimal.dart';

import 'package:mercatto/features/products/data/dto/product_dto.dart';
import 'package:mercatto/features/products/domain/entities/product.dart';

class ProductMapper {
  static Product toDomain(ProductDto dto) => Product(
    id: dto.id,
    name: dto.name,
    categoryId: dto.categoryId,
    unitId: dto.unitId,
    isBasic: dto.isBasic,
    stockMin: Decimal.parse(dto.stockMin),
    minProfitPct: dto.minProfitPct != null ? Decimal.parse(dto.minProfitPct!) : null,
    baseCostPrice: dto.baseCostPrice != null ? Decimal.parse(dto.baseCostPrice!) : null,
    costSelectionCriteria: dto.costSelectionCriteria,
    costReferenceSupplierId: dto.costReferenceSupplierId,
  );

  static ProductDto toDto(Product domain) => ProductDto(
    id: domain.id,
    name: domain.name,
    categoryId: domain.categoryId,
    unitId: domain.unitId,
    isBasic: domain.isBasic,
    stockMin: domain.stockMin.toString(),
    minProfitPct: domain.minProfitPct?.toString(),
    baseCostPrice: domain.baseCostPrice?.toString(),
    costSelectionCriteria: domain.costSelectionCriteria,
    costReferenceSupplierId: domain.costReferenceSupplierId,
  );
}