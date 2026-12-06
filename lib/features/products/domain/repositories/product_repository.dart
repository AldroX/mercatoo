/// Contrato de repositorio de productos.

library;

import 'package:mercatto/features/products/domain/entities/product.dart';
import 'package:mercatto/features/products/domain/entities/product_image.dart';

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
}
