class SupplierDto {
  final String id;
  final String name;
  final String? contactName;
  final String? phone;
  final String? email;
  final String? address;
  final String? notes;
  final bool isActive;
  final String createdAt;

  const SupplierDto({
    required this.id,
    required this.name,
    this.contactName,
    this.phone,
    this.email,
    this.address,
    this.notes,
    required this.isActive,
    required this.createdAt,
  });

  /// Crea un DTO a partir de un mapa de datos.
  factory SupplierDto.fromMap(Map<String, dynamic> map) => SupplierDto(
    id: map['id'] as String,
    name: map['name'] as String,
    contactName: map['contact_name'] as String?,
    phone: map['phone'] as String?,
    email: map['email'] as String?,
    address: map['address'] as String?,
    notes: map['notes'] as String?,
    isActive: map['is_active'] == 1,
    createdAt: map['created_at'] as String,
  );

  /// Convierte a mapa para persistencia.
  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'contact_name': contactName,
    'phone': phone,
    'email': email,
    'address': address,
    'notes': notes,
    'is_active': isActive ? 1 : 0,
    'created_at': createdAt,
  };
}
