/// Categoría de producto con soporte para jerarquía (padre/hijo).
class Category {
  final String id;
  final String name;
  final String? parentId;

  const Category({
    required this.id,
    required this.name,
    this.parentId,
  });

  factory Category.fromMap(Map<String, dynamic> map) => Category(
    id: map['id'] as String,
    name: map['name'] as String,
    parentId: map['parent_id'] as String?,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'parent_id': parentId,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}