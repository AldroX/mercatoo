/// Proveedores de Riverpod para el feature productos.

library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mercatto/core/errors/either.dart';
import 'package:mercatto/features/products/data/datasources/product_local_datasource.dart';
import 'package:mercatto/features/products/domain/entities/category.dart';
import 'package:mercatto/features/products/domain/entities/price_history.dart';
import 'package:mercatto/features/products/domain/entities/product.dart';
import 'package:mercatto/features/products/domain/repositories/category_repository.dart';
import 'package:mercatto/features/products/domain/repositories/product_repository.dart';
import 'package:mercatto/features/products/domain/usecases/usecases.dart';

/// Proveedor del datasource local de productos.
final productLocalDatasourceProvider = Provider<ProductLocalDatasource>((ref) {
  throw UnimplementedError(
    'productLocalDatasourceProvider debe sobrescribirse en el bootstrap.',
  );
});

/// Proveedor del repositorio de productos.
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  throw UnimplementedError(
    'productRepositoryProvider debe sobrescribirse en el bootstrap.',
  );
});

/// Proveedor del repositorio de categorías.
final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  throw UnimplementedError(
    'categoryRepositoryProvider debe sobrescribirse en el bootstrap.',
  );
});

/// Proveedor del caso de uso GetCategories.
final getCategoriesProvider = Provider<GetCategories>((ref) {
  final repo = ref.watch(categoryRepositoryProvider);
  return GetCategories(repo);
});

/// Proveedor del caso de uso GetCategoryById.
final getCategoryByIdProvider = Provider<GetCategoryById>((ref) {
  final repo = ref.watch(categoryRepositoryProvider);
  return GetCategoryById(repo);
});

/// Proveedor del caso de uso CreateCategory.
final createCategoryProvider = Provider<CreateCategory>((ref) {
  final repo = ref.watch(categoryRepositoryProvider);
  return CreateCategory(repo);
});

/// Proveedor del caso de uso UpdateCategory.
final updateCategoryProvider = Provider<UpdateCategory>((ref) {
  final repo = ref.watch(categoryRepositoryProvider);
  return UpdateCategory(repo);
});

/// Proveedor del caso de uso DeleteCategory.
final deleteCategoryProvider = Provider<DeleteCategory>((ref) {
  final repo = ref.watch(categoryRepositoryProvider);
  return DeleteCategory(repo);
});

/// Proveedor del caso de uso GetProducts.
final getProductsProvider = Provider<GetProducts>((ref) {
  final repo = ref.watch(productRepositoryProvider);
  return GetProducts(repo);
});

/// Proveedor del caso de uso GetProductById.
final getProductByIdProvider = Provider<GetProductById>((ref) {
  final repo = ref.watch(productRepositoryProvider);
  return GetProductById(repo);
});

/// Resultado asincrónico para cargar un producto por ID.
final productByIdProvider =
    FutureProvider.family<Either<Failure, Product>, String>((ref, id) async {
      final useCase = ref.watch(getProductByIdProvider);
      return useCase(id);
    });

/// Proveedor del caso de uso CreateProduct.
final createProductProvider = Provider<CreateProduct>((ref) {
  final repo = ref.watch(productRepositoryProvider);
  return CreateProduct(repo);
});

/// Proveedor del caso de uso UpdateProduct.
final updateProductProvider = Provider<UpdateProduct>((ref) {
  final repo = ref.watch(productRepositoryProvider);
  return UpdateProduct(repo);
});

/// Proveedor del caso de uso DeleteProduct.
final deleteProductProvider = Provider<DeleteProduct>((ref) {
  final repo = ref.watch(productRepositoryProvider);
  return DeleteProduct(repo);
});

/// Proveedor del caso de uso GetProductImages.
final getProductImagesProvider = Provider<GetProductImages>((ref) {
  final repo = ref.watch(productRepositoryProvider);
  return GetProductImages(repo);
});

/// Proveedor del caso de uso AddProductImage.
final addProductImageProvider = Provider<AddProductImage>((ref) {
  final repo = ref.watch(productRepositoryProvider);
  return AddProductImage(repo);
});

/// Proveedor del caso de uso DeleteProductImage.
final deleteProductImageProvider = Provider<DeleteProductImage>((ref) {
  final repo = ref.watch(productRepositoryProvider);
  return DeleteProductImage(repo);
});

/// Proveedor del caso de uso GetProductPriceHistory.
final getProductPriceHistoryProvider = Provider<GetProductPriceHistory>((ref) {
  final repo = ref.watch(productRepositoryProvider);
  return GetProductPriceHistory(repo);
});

/// Estado de las categorías.
class CategoriesState {
  final List<Category> categories;
  final bool isLoading;
  final String? error;

  const CategoriesState({
    this.categories = const [],
    this.isLoading = false,
    this.error,
  });

  CategoriesState copyWith({
    List<Category>? categories,
    bool? isLoading,
    String? error,
  }) {
    return CategoriesState(
      categories: categories ?? this.categories,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notificador de categorías.
class CategoriesNotifier extends StateNotifier<CategoriesState> {
  final GetCategories _getCategories;

  CategoriesNotifier(this._getCategories) : super(const CategoriesState());

  Future<void> load({String? parentId}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _getCategories(parentId: parentId);
      result.fold(
        (failure) =>
            state = state.copyWith(isLoading: false, error: failure.message),
        (categories) =>
            state = state.copyWith(isLoading: false, categories: categories),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

/// Proveedor del notificador de categorías.
final categoriesNotifierProvider =
    StateNotifierProvider<CategoriesNotifier, CategoriesState>((ref) {
      final useCase = ref.watch(getCategoriesProvider);
      return CategoriesNotifier(useCase);
    });

/// Estado de los productos.
class ProductsState {
  final List<Product> products;
  final bool isLoading;
  final String? error;

  const ProductsState({
    this.products = const [],
    this.isLoading = false,
    this.error,
  });

  ProductsState copyWith({
    List<Product>? products,
    bool? isLoading,
    String? error,
  }) {
    return ProductsState(
      products: products ?? this.products,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notificador de productos.
class ProductsNotifier extends StateNotifier<ProductsState> {
  final GetProducts _getProducts;

  ProductsNotifier(this._getProducts) : super(const ProductsState());

  Future<void> load({String? categoryId, String? query, bool? isBasic}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _getProducts(
        categoryId: categoryId,
        query: query,
        isBasic: isBasic,
      );
      result.fold(
        (failure) =>
            state = state.copyWith(isLoading: false, error: failure.message),
        (products) =>
            state = state.copyWith(isLoading: false, products: products),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

/// Proveedor del notificador de productos.
final productsNotifierProvider =
    StateNotifierProvider<ProductsNotifier, ProductsState>((ref) {
      final useCase = ref.watch(getProductsProvider);
      return ProductsNotifier(useCase);
    });

/// Estado del historial de precios.
class PriceHistoryState {
  final List<PriceHistory> history;
  final bool isLoading;
  final String? error;

  const PriceHistoryState({
    this.history = const [],
    this.isLoading = false,
    this.error,
  });

  PriceHistoryState copyWith({
    List<PriceHistory>? history,
    bool? isLoading,
    String? error,
  }) {
    return PriceHistoryState(
      history: history ?? this.history,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notificador del historial de precios.
class PriceHistoryNotifier extends StateNotifier<PriceHistoryState> {
  final GetProductPriceHistory _getProductPriceHistory;

  PriceHistoryNotifier(this._getProductPriceHistory) : super(const PriceHistoryState());

  Future<void> load(String productId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _getProductPriceHistory(productId);
      result.fold(
        (failure) =>
            state = state.copyWith(isLoading: false, error: failure.message),
        (history) =>
            state = state.copyWith(isLoading: false, history: history),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

/// Proveedor del notificador del historial de precios.
final priceHistoryNotifierProvider =
    StateNotifierProvider<PriceHistoryNotifier, PriceHistoryState>((ref) {
      final useCase = ref.watch(getProductPriceHistoryProvider);
      return PriceHistoryNotifier(useCase);
    });
