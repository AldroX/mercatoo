/// Implementación del repositorio de categorías.

import 'package:mercatto/features/products/data/datasources/product_local_datasource.dart';
import 'package:mercatto/features/products/data/dto/category_dto.dart';
import 'package:mercatto/features/products/data/mappers/category_mapper.dart';
import 'package:mercatto/features/products/domain/entities/category.dart';
import 'package:mercatto/features/products/domain/repositories/category_repository.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final ProductLocalDatasource _datasource;

  CategoryRepositoryImpl(this._datasource);

  @override
  Future<List<Category>> getCategories({String? parentId}) async {
    final dtos = await _datasource.getCategories(parentId: parentId);
    return dtos.map((dto) => CategoryMapper.toDomain(dto)).toList();
  }

  @override
  Future<Category> getCategoryById(String id) async {
    final dto = await _datasource.getCategoryById(id);
    if (dto == null) {
      throw Exception('Categoría no encontrada: $id');
    }
    return CategoryMapper.toDomain(dto);
  }

  @override
  Future<String> createCategory(Category category) async {
    final dto = CategoryMapper.toDto(category);
    await _datasource.insertCategory(dto);
    return dto.id;
  }

  @override
  Future<void> updateCategory(Category category) async {
    final dto = CategoryMapper.toDto(category);
    await _datasource.updateCategory(dto);
  }

  @override
  Future<void> deleteCategory(String id) async {
    await _datasource.deleteCategory(id);
  }
}