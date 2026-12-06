/// Casos de uso para productos y categorías.

library;

import 'package:mercatto/core/errors/either.dart';
import '../entities/category.dart';
import '../entities/product.dart';
import '../entities/product_image.dart';
import '../entities/price_history.dart';
import '../repositories/category_repository.dart';
import '../repositories/product_repository.dart';

/// Caso de uso: obtener todas las categorías.
class GetCategories {
  final CategoryRepository repository;

  GetCategories(this.repository);

  Future<Either<Failure, List<Category>>> call({String? parentId}) async {
    try {
      final categories = await repository.getCategories(parentId: parentId);
      return right(categories);
    } catch (e) {
      return left(Failure.database(message: 'Error obteniendo categorías: $e'));
    }
  }
}

/// Caso de uso: obtener categoría por ID.
class GetCategoryById {
  final CategoryRepository repository;

  GetCategoryById(this.repository);

  Future<Either<Failure, Category>> call(String id) async {
    try {
      final category = await repository.getCategoryById(id);
      return right(category);
    } catch (e) {
      return left(Failure.database(message: 'Error obteniendo categoría: $e'));
    }
  }
}

/// Caso de uso: crear categoría.
class CreateCategory {
  final CategoryRepository repository;

  CreateCategory(this.repository);

  Future<Either<Failure, String>> call(Category category) async {
    try {
      final id = await repository.createCategory(category);
      return right(id);
    } catch (e) {
      return left(Failure.database(message: 'Error creando categoría: $e'));
    }
  }
}

/// Caso de uso: actualizar categoría.
class UpdateCategory {
  final CategoryRepository repository;

  UpdateCategory(this.repository);

  Future<Either<Failure, void>> call(Category category) async {
    try {
      await repository.updateCategory(category);
      return right(null);
    } catch (e) {
      return left(
        Failure.database(message: 'Error actualizando categoría: $e'),
      );
    }
  }
}

/// Caso de uso: eliminar categoría.
class DeleteCategory {
  final CategoryRepository repository;

  DeleteCategory(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    try {
      await repository.deleteCategory(id);
      return right(null);
    } catch (e) {
      return left(Failure.database(message: 'Error eliminando categoría: $e'));
    }
  }
}

/// Caso de uso: obtener productos.
class GetProducts {
  final ProductRepository repository;

  GetProducts(this.repository);

  Future<Either<Failure, List<Product>>> call({
    String? categoryId,
    String? query,
    bool? isBasic,
  }) async {
    try {
      final products = await repository.getProducts(
        categoryId: categoryId,
        query: query,
        isBasic: isBasic,
      );
      return right(products);
    } catch (e) {
      return left(Failure.database(message: 'Error obteniendo productos: $e'));
    }
  }
}

/// Caso de uso: obtener producto por ID.
class GetProductById {
  final ProductRepository repository;

  GetProductById(this.repository);

  Future<Either<Failure, Product>> call(String id) async {
    try {
      final product = await repository.getProductById(id);
      return right(product);
    } catch (e) {
      return left(Failure.database(message: 'Error obteniendo producto: $e'));
    }
  }
}

/// Caso de uso: crear producto.
class CreateProduct {
  final ProductRepository repository;

  CreateProduct(this.repository);

  Future<Either<Failure, String>> call(Product product) async {
    try {
      final id = await repository.createProduct(product);
      return right(id);
    } catch (e) {
      return left(Failure.database(message: 'Error creando producto: $e'));
    }
  }
}

/// Caso de uso: actualizar producto.
class UpdateProduct {
  final ProductRepository repository;

  UpdateProduct(this.repository);

  Future<Either<Failure, void>> call(Product product) async {
    try {
      await repository.updateProduct(product);
      return right(null);
    } catch (e) {
      return left(Failure.database(message: 'Error actualizando producto: $e'));
    }
  }
}

/// Caso de uso: eliminar producto.
class DeleteProduct {
  final ProductRepository repository;

  DeleteProduct(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    try {
      await repository.deleteProduct(id);
      return right(null);
    } catch (e) {
      return left(Failure.database(message: 'Error eliminando producto: $e'));
    }
  }
}

/// Caso de uso: obtener imágenes de producto.
class GetProductImages {
  final ProductRepository repository;

  GetProductImages(this.repository);

  Future<Either<Failure, List<ProductImage>>> call(String productId) async {
    try {
      final images = await repository.getProductImages(productId);
      return right(images);
    } catch (e) {
      return left(Failure.database(message: 'Error obteniendo imágenes: $e'));
    }
  }
}

/// Caso de uso: agregar imagen a producto.
class AddProductImage {
  final ProductRepository repository;

  AddProductImage(this.repository);

  Future<Either<Failure, String>> call(ProductImage image) async {
    try {
      final id = await repository.addProductImage(image);
      return right(id);
    } catch (e) {
      return left(Failure.database(message: 'Error agregando imagen: $e'));
    }
  }
}

/// Caso de uso: eliminar imagen de producto.
class DeleteProductImage {
  final ProductRepository repository;

  DeleteProductImage(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    try {
      await repository.deleteProductImage(id);
      return right(null);
    } catch (e) {
      return left(Failure.database(message: 'Error eliminando imagen: $e'));
    }
  }
}

/// Caso de uso: obtener historial de precios de un producto.
class GetProductPriceHistory {
  final ProductRepository repository;

  GetProductPriceHistory(this.repository);

  Future<Either<Failure, List<PriceHistory>>> call(String productId) async {
    try {
      final history = await repository.getPriceHistory(productId);
      return right(history);
    } catch (e) {
      return left(
        Failure.database(message: 'Error obteniendo historial de precios: $e'),
      );
    }
  }
}
