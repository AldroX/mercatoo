/// Contrato de repositorio de Categoría.
library;

import '../entities/category.dart';

abstract class CategoryRepository {
  Future<List<Category>> getCategories({String? parentId});
  Future<Category> getCategoryById(String id);
  Future<String> createCategory(Category category);
  Future<void> updateCategory(Category category);
  Future<void> deleteCategory(String id);
}