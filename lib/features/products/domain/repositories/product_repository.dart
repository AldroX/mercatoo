/// Contrato de repositorio de productos.

library;

import 'package:mercatto/features/products/domain/entities/product.dart';
import 'package:mercatto/features/products/domain/entities/product_image.dart';
import 'package:mercatto/features/products/domain/entities/price_history.dart';

abstract class ProductRepository {
  Future<List<Product>> getProducts({
    String? categoryId,
    String? query,
    bool? isBasic,
  });
  Future<Product> getProductById(String id);
  Future<String> createProduct(Product product);
  Future<void> updateProduct(Product product);
  Future<void> deleteProduct(String id);
  Future<List<ProductImage>> getProductImages(String productId);
  Future<String> addProductImage(ProductImage image);
  Future<void> deleteProductImage(String id);
  Future<List<PriceHistory>> getPriceHistory(String productId);
  Future<String> insertPriceHistory(PriceHistory priceHistory);
  Future<PriceHistory?> getCurrentPrice(String productId);
}
