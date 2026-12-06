library;

/// Implementación en memoria del datasource de productos (para desarrollo y pruebas).
import 'package:mercatto/features/products/data/dto/category_dto.dart';
import 'package:mercatto/features/products/data/dto/product_dto.dart';
import 'package:mercatto/features/products/data/dto/product_image_dto.dart';
import 'package:mercatto/features/products/data/dto/price_history_dto.dart';
import 'package:mercatto/features/products/data/datasources/exchange_rate_local_datasource_interface.dart';
import 'package:mercatto/features/products/data/datasources/product_local_datasource_interface.dart';
import 'package:mercatto/features/products/data/dtos/currency_dto.dart';
import 'package:mercatto/features/products/domain/entities/exchange_rate.dart';

class InMemoryProductLocalDatasource
    implements ProductLocalDatasourceInterface, ExchangeRateLocalDatasourceInterface {
  final List<CurrencyDto> _currencies = [];
  final List<ExchangeRate> _exchangeRates = [];
  final List<CategoryDto> _categories = [];
  final List<ProductDto> _products = [];
  final List<ProductImageDto> _images = [];
  final List<PriceHistoryDto> _priceHistory = [];

  @override
  Future<List<CurrencyDto>> getCurrencies() async {
    return _currencies;
  }

  @override
  Future<CurrencyDto?> getBaseCurrency() async {
    final base = _currencies.where((c) => c.isBase);
    return base.isNotEmpty ? base.first : null;
  }

  @override
  Future<void> insertCurrency(CurrencyDto currency) async {
    _currencies.add(currency);
  }

  @override
  Future<void> setBaseCurrency(String id) async {
    final idx = _currencies.indexWhere((c) => c.id == id);
    if (idx != -1) {
      _currencies[idx] = _currencies[idx].copyWith(isBase: _currencies[idx].id == id);
    }
  }

  @override
  Future<List<ExchangeRate>> getRateHistory(
    String fromCurrencyId,
    String toCurrencyId,
  ) async {
    return _exchangeRates
        .where((r) => r.fromCurrencyId == fromCurrencyId && r.toCurrencyId == toCurrencyId)
        .toList();
  }

  @override
  Future<ExchangeRate?> getCurrentRate(
    String fromCurrencyId,
    String toCurrencyId,
  ) async {
    final rates = _exchangeRates.where(
      (r) => r.fromCurrencyId == fromCurrencyId && r.toCurrencyId == toCurrencyId && r.isCurrent,
    );
    return rates.isNotEmpty ? rates.first : null;
  }

  @override
  Future<void> insertExchangeRate(ExchangeRate rate) async {
    _exchangeRates.add(rate);
  }

  @override
  Future<void> setCurrentRate(String id, bool isCurrent) async {
    final index = _exchangeRates.indexWhere((r) => r.id == id);
    if (index != -1) {
      final old = _exchangeRates[index];
      _exchangeRates[index] = ExchangeRate(
        id: old.id,
        fromCurrencyId: old.fromCurrencyId,
        toCurrencyId: old.toCurrencyId,
        rate: old.rate,
        recordedAt: old.recordedAt,
        isCurrent: isCurrent,
      );
    }
  }

  // --- Products ---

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

  // --- Product Images ---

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

  // --- Price History ---

  @override
  Future<List<PriceHistoryDto>> getPriceHistory(String productId) async {
    return _priceHistory
        .where((p) => p.productId == productId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Future<String> insertPriceHistory(PriceHistoryDto priceHistory) async {
    if (priceHistory.isCurrent) {
      for (final item in _priceHistory) {
        if (item.productId == priceHistory.productId && item.isCurrent) {
          final index = _priceHistory.indexWhere(
            (p) => p.productId == priceHistory.productId && p.isCurrent,
          );
          if (index != -1) {
            _priceHistory[index] = PriceHistoryDto(
              id: item.id,
              productId: item.productId,
              commerceName: item.commerceName,
              purchasePrice: item.purchasePrice,
              date: item.date,
              isCurrent: false,
            );
          }
        }
      }
    }
    _priceHistory.add(priceHistory);
    return priceHistory.id;
  }

  @override
  Future<PriceHistoryDto?> getCurrentPrice(String productId) async {
    final current = _priceHistory.where(
      (p) => p.productId == productId && p.isCurrent,
    );
    return current.isNotEmpty ? current.first : null;
  }
}
