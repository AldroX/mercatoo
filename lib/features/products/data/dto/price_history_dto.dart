/// DTO de historial de precios para la capa de datos.
class PriceHistoryDto {
  final String id;
  final String productId;
  final String commerceName;
  final String purchasePrice;
  final String date;
  final bool isCurrent;

  const PriceHistoryDto({
    required this.id,
    required this.productId,
    required this.commerceName,
    required this.purchasePrice,
    required this.date,
    required this.isCurrent,
  });

  factory PriceHistoryDto.fromMap(Map<String, dynamic> map) => PriceHistoryDto(
    id: map['id'] as String,
    productId: map['product_id'] as String,
    commerceName: map['commerce_name'] as String,
    purchasePrice: map['purchase_price'].toString(),
    date: map['date'].toString(),
    isCurrent: map['is_current'] == 1,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'product_id': productId,
    'commerce_name': commerceName,
    'purchase_price': purchasePrice,
    'date': date,
    'is_current': isCurrent ? 1 : 0,
  };
}
