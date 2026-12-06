/// DTO de Imagen de Producto para la capa de datos.
class ProductImageDto {
  final String id;
  final String productId;
  final String path;

  const ProductImageDto({
    required this.id,
    required this.productId,
    required this.path,
  });

  factory ProductImageDto.fromMap(Map<String, dynamic> map) => ProductImageDto(
    id: map['id'] as String,
    productId: map['product_id'] as String,
    path: map['path'] as String,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'product_id': productId,
    'path': path,
  };
}