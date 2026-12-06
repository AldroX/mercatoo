/// DTO de Categoría para la capa de datos.
class CategoryDto {
  final String id;
  final String name;
  final String? parentId;

  const CategoryDto({
    required this.id,
    required this.name,
    this.parentId,
  });

  factory CategoryDto.fromMap(Map<String, dynamic> map) => CategoryDto(
    id: map['id'] as String,
    name: map['name'] as String,
    parentId: map['parent_id'] as String?,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'parent_id': parentId,
  };
}