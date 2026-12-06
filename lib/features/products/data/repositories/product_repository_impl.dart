/// Implementación del repositorio de productos.

library;

import 'package:mercatto/features/products/data/datasources/product_local_datasource.dart';
import 'package:mercatto/features/products/data/mappers/price_history_mapper.dart';
import 'package:mercatto/features/products/data/mappers/product_image_mapper.dart';
import 'package:mercatto/features/products/data/mappers/product_mapper.dart';
import 'package:mercatto/features/products/domain/entities/product.dart';
import 'package:mercatto/features/products/domain/entities/product_image.dart';
import 'package:mercatto/features/products/domain/entities/price_history.dart';
import 'package:mercatto/features/products/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductLocalDatasource _datasource;

  ProductRepositoryImpl(this._datasource);

  @override
  Future<List<Product>> getProducts({
    String? categoryId,
    String? query,
    bool? isBasic,
  }) async {
    final dtos = await _datasource.getProducts(
      categoryId: categoryId,
      query: query,
      isBasic: isBasic,
    );
    return dtos.map((dto) => ProductMapper.toDomain(dto)).toList();
  }

  @override
  Future<Product> getProductById(String id) async {
    final dto = await _datasource.getProductById(id);
    if (dto == null) {
      throw Exception('Producto no encontrado: $id');
    }
    return ProductMapper.toDomain(dto);
  }

  @override
  Future<String> createProduct(Product product) async {
    final dto = ProductMapper.toDto(product);
    await _datasource.insertProduct(dto);
    return dto.id;
  }

  @override
  Future<void> updateProduct(Product product) async {
    final dto = ProductMapper.toDto(product);
    await _datasource.updateProduct(dto);
  }

  @override
  Future<void> deleteProduct(String id) async {
    await _datasource.deleteProduct(id);
  }

  // --- Product Images ---

  @override
  Future<List<ProductImage>> getProductImages(String productId) async {
    final dtos = await _datasource.getProductImages(productId);
    return dtos.map((dto) => ProductImageMapper.toDomain(dto)).toList();
  }

  @override
  Future<String> addProductImage(ProductImage image) async {
    final dto = ProductImageMapper.toDto(image);
    await _datasource.insertProductImage(dto);
    return dto.id;
  }

  @override
  Future<void> deleteProductImage(String id) async {
    await _datasource.deleteProductImage(id);
  }

  // --- Price History ---

  @override
  Future<List<PriceHistory>> getPriceHistory(String productId) async {
    final dtos = await _datasource.getPriceHistory(productId);
    return dtos.map((dto) => PriceHistoryMapper.toDomain(dto)).toList();
  }

  @override
  Future<String> insertPriceHistory(PriceHistory priceHistory) async {
    final dto = PriceHistoryMapper.toDto(priceHistory);
    return _datasource.insertPriceHistory(dto);
  }

  @override
  Future<PriceHistory?> getCurrentPrice(String productId) async {
    final dto = await _datasource.getCurrentPrice(productId);
    if (dto == null) {
      return null;
    }
    return PriceHistoryMapper.toDomain(dto);
  }
}
