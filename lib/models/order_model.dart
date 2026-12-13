import 'order_item_model.dart';

class OrderModel {
  final int? id;
  final int userId;
  final int totalAmount;
  final String status;
  final String shippingAddress;
  final DateTime createdAt;
  final String? shippingCourier;
  final String? paymentMethod;
  final String paymentStatus;
  final int cashReceived;
  final String? customerName;
  final List<OrderItemModel> items;

  OrderModel({
    this.id,
    required this.userId,
    required this.totalAmount,
    required this.status,
    required this.shippingAddress,
    required this.createdAt,
    this.shippingCourier,
    this.paymentMethod,
    this.paymentStatus = 'Belum Dibayar',
    this.cashReceived = 0,
    this.customerName,
    this.items = const [],
  });

  factory OrderModel.fromMap(
    Map<String, dynamic> map, {
    List<OrderItemModel> items = const [],
  }) {
    return OrderModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      totalAmount: (map['total_amount'] as num).toInt(),
      status: map['status'] as String,
      shippingAddress: map['shipping_address'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      shippingCourier: map['shipping_courier'] as String?,
      paymentMethod: map['payment_method'] as String?,
      paymentStatus: map['payment_status'] as String? ?? 'Belum Dibayar',
      cashReceived: (map['cash_received'] as num?)?.toInt() ?? 0,
      customerName: map['customer_name'] as String?,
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
      'shipping_courier': shippingCourier,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
      'cash_received': cashReceived,
      'customer_name': customerName,
    };
  }
}