class OrderItemModel {
  final int? id;
  final int? orderId;
  final int productId;
  final String productName;
  final String grindType;
  final int price;
  final int quantity;
  final String imageUrl;

  OrderItemModel({
    this.id,
    this.orderId,
    required this.productId,
    required this.productName,
    required this.grindType,
    required this.price,
    required this.quantity,
    this.imageUrl = '',
  });

  int get subtotal => price * quantity;

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      id: map['id'] as int?,
      orderId: map['order_id'] as int?,
      productId: map['product_id'] as int,
      productName: map['product_name'] as String,
      grindType: map['grind_type'] as String,
      price: (map['price'] as num).toInt(),
      quantity: map['quantity'] as int,
      imageUrl: (map['image_url'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'product_id': productId,
      'product_name': productName,
      'grind_type': grindType,
      'price': price,
      'quantity': quantity,
      'image_url': imageUrl,
    };
  }
}
