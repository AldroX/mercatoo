/// Mapper entre CategoryDto y Category.
library;

import 'package:mercatto/features/products/data/dto/category_dto.dart';
import 'package:mercatto/features/products/domain/entities/category.dart';

class CategoryMapper {
  static Category toDomain(CategoryDto dto) => Category(
    id: dto.id,
    name: dto.name,
    parentId: dto.parentId,
  );

  static CategoryDto toDto(Category domain) => CategoryDto(
    id: domain.id,
    name: domain.name,
    parentId: domain.parentId,
  );
}