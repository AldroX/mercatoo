/// DTO de Combo para la capa de datos.
import 'package:decimal/decimal.dart';

class ComboDto {
  final String id;
  final String name;
  final String? description;
  final String defaultProfitMarginPct;
  final String isActive;
  final String createdAt;
  final String? updatedAt;

  const ComboDto({
    required this.id,
    required this.name,
    this.description,
    required this.defaultProfitMarginPct,
    required this.isActive,
    required this.createdAt,
    this.updatedAt,
  });

  factory ComboDto.fromMap(Map<String, dynamic> map) => ComboDto(
    id: map['id'] as String,
    name: map['name'] as String,
    description: map['description'] as String?,
    defaultProfitMarginPct: map['default_profit_margin_pct'] as String,
    isActive: map['is_active'] as String,
    createdAt: map['created_at'] as String,
    updatedAt: map['updated_at'] as String?,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'description': description,
    'default_profit_margin_pct': defaultProfitMarginPct,
    'is_active': isActive,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };
}
