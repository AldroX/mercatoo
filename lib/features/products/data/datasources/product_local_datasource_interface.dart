import 'package:mercatto/features/products/data/dto/category_dto.dart';
import 'package:mercatto/features/products/data/dto/product_dto.dart';
import 'package:mercatto/features/products/data/dto/product_image_dto.dart';
import 'package:mercatto/features/products/data/dto/price_history_dto.dart';

abstract class ProductLocalDatasourceInterface {
  Future<List<CategoryDto>> getCategories({String? parentId});
  Future<CategoryDto?> getCategoryById(String id);
  Future<void> insertCategory(CategoryDto category);
  Future<void> updateCategory(CategoryDto category);
  Future<void> deleteCategory(String id);
  Future<List<ProductDto>> getProducts({
    String? categoryId,
    String? query,
    bool? isBasic,
  });
  Future<ProductDto?> getProductById(String id);
  Future<void> insertProduct(ProductDto product);
  Future<void> updateProduct(ProductDto product);
  Future<void> deleteProduct(String id);
  Future<List<ProductImageDto>> getProductImages(String productId);
  Future<void> insertProductImage(ProductImageDto image);
  Future<void> deleteProductImage(String id);
  Future<List<PriceHistoryDto>> getPriceHistory(String productId);
  Future<String> insertPriceHistory(PriceHistoryDto priceHistory);
  Future<PriceHistoryDto?> getCurrentPrice(String productId);
}
