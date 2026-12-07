/// Mapper entre ProductImageDto y ProductImage.
library;

import 'package:mercatto/features/products/data/dto/product_image_dto.dart';
import 'package:mercatto/features/products/domain/entities/product_image.dart';

class ProductImageMapper {
  static ProductImage toDomain(ProductImageDto dto) => ProductImage(
    id: dto.id,
    productId: dto.productId,
    path: dto.path,
  );

  static ProductImageDto toDto(ProductImage domain) => ProductImageDto(
    id: domain.id,
    productId: domain.productId,
    path: domain.path,
  );
}