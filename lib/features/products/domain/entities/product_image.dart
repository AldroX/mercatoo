/// Imagen de producto.
class ProductImage {
  final String id;
  final String productId;
  final String path;

  const ProductImage({
    required this.id,
    required this.productId,
    required this.path,
  });

  factory ProductImage.fromMap(Map<String, dynamic> map) => ProductImage(
    id: map['id'] as String,
    productId: map['product_id'] as String,
    path: map['path'] as String,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'product_id': productId,
    'path': path,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductImage && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}