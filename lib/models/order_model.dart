import 'order_item_model.dart';

class OrderModel {
  final int? id;
  final int userId;
  final int totalAmount;
  final String status;
  final String shippingAddress;
  final DateTime createdAt;
  final List<OrderItemModel> items;

  OrderModel({
    this.id,
    required this.userId,
    required this.totalAmount,
    required this.status,
    required this.shippingAddress,
    required this.createdAt,
    this.items = const [],
  });

  factory OrderModel.fromMap(
    Map<String, dynamic> map, {
    List<OrderItemModel> items = const [],
  }) {
    return OrderModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      totalAmount: map['total_amount'] as int,
      status: map['status'] as String,
      shippingAddress: map['shipping_address'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      items: items,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'total_amount': totalAmount,
      'status': status,
      'shipping_address': shippingAddress,
      'created_at': createdAt.toIso8601String(),
    };
  }
}