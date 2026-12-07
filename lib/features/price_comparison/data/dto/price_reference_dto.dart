/// DTO de Referencia de Precio para la capa de datos.
library;

class PriceReferenceDto {
  final String id;
  final String productId;
  final String supplierId;
  final String price;
  final String currency;
  final String quantity;
  final String unit;
  final String date; // ISO8601
  final String? location;
  final String? ownCost; // Costo propio del producto

  const PriceReferenceDto({
    required this.id,
    required this.productId,
    required this.supplierId,
    required this.price,
    required this.currency,
    required this.quantity,
    required this.unit,
    required this.date,
    this.location,
    this.ownCost,
  });

  factory PriceReferenceDto.fromMap(Map<String, dynamic> map) =>
      PriceReferenceDto(
        id: map['id'] as String,
        productId: map['product_id'] as String,
        supplierId: map['supplier_id'] as String,
        price: map['price'] as String,
        currency: map['currency'] as String,
        quantity: map['quantity'] as String,
        unit: map['unit'] as String,
        date: map['date'] as String,
        location: map['location'] as String?,
        ownCost: map['own_cost'] as String?,
      );

  Map<String, dynamic> toMap() => {
    'id': id,
    'product_id': productId,
    'supplier_id': supplierId,
    'price': price,
    'currency': currency,
    'quantity': quantity,
    'unit': unit,
    'date': date,
    'location': location,
    'own_cost': ownCost,
  };
}
