library;

/// Contrato local de acceso a categorías, productos e imágenes.
import 'package:mercatto/features/products/data/dto/category_dto.dart';
import 'package:mercatto/features/products/data/dto/product_dto.dart';
import 'package:mercatto/features/products/data/dto/product_image_dto.dart';
import 'package:mercatto/features/products/data/datasources/product_local_datasource_interface.dart';

class ProductLocalDatasource implements ProductLocalDatasourceInterface {
  final List<CategoryDto> _categories = [];
  final List<ProductDto> _products = [];
  final List<ProductImageDto> _images = [];

  @override
  Future<List<CategoryDto>> getCategories({String? parentId}) async {
    return _categories.where((c) => parentId == null || c.parentId == parentId).toList();
  }

  @override
  Future<CategoryDto?> getCategoryById(String id) async {
    final cats = _categories.where((c) => c.id == id);
    return cats.isNotEmpty ? cats.first : null;
  }

  @override
  Future<void> insertCategory(CategoryDto category) async {
    _categories.add(category);
  }

  @override
  Future<void> updateCategory(CategoryDto category) async {
    final index = _categories.indexWhere((c) => c.id == category.id);
    if (index != -1) {
      _categories[index] = category;
    }
  }

  @override
  Future<void> deleteCategory(String id) async {
    _categories.removeWhere((c) => c.id == id);
  }

  @override
  Future<List<ProductDto>> getProducts({
    String? categoryId,
    String? query,
    bool? isBasic,
  }) async {
    return _products.where((product) {
      if (categoryId != null && product.categoryId != categoryId) return false;
      if (query != null && query.isNotEmpty) {
        final queryLower = query.toLowerCase();
        if (!product.name.toLowerCase().contains(queryLower)) return false;
      }
      if (isBasic != null && product.isBasic != isBasic) return false;
      return true;
    }).toList();
  }

  @override
  Future<ProductDto?> getProductById(String id) async {
    final prods = _products.where((p) => p.id == id);
    return prods.isNotEmpty ? prods.first : null;
  }

  @override
  Future<void> insertProduct(ProductDto product) async {
    _products.add(product);
  }

  @override
  Future<void> updateProduct(ProductDto product) async {
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index != -1) {
      _products[index] = product;
    }
  }

  @override
  Future<void> deleteProduct(String id) async {
    _products.removeWhere((p) => p.id == id);
  }

  @override
  Future<List<ProductImageDto>> getProductImages(String productId) async {
    return _images.where((i) => i.productId == productId).toList();
  }

  @override
  Future<void> insertProductImage(ProductImageDto image) async {
    _images.add(image);
  }

  @override
  Future<void> deleteProductImage(String id) async {
    _images.removeWhere((i) => i.id == id);
  }
}
