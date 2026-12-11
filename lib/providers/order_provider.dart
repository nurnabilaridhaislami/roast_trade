import 'package:flutter/material.dart';
import '../models/cart_item_model.dart';
import '../models/order_item_model.dart';
import '../models/order_model.dart';

class OrderProvider extends ChangeNotifier {
  final List<OrderModel> _orders = [];
  bool _isLoading = false;

  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;

  Future<void> createOrder({
    required int userId,
    required List<CartItemModel> cartItems,
    required String shippingAddress,
  }) async {
    if (cartItems.isEmpty) return;

    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 400));

    final newOrderId = _orders.length + 1;
    int totalAmount = 0;

    final orderItems = cartItems.map((cartItem) {
      totalAmount += cartItem.subtotal;
      return OrderItemModel(
        orderId: newOrderId,
        productId: cartItem.product.id ?? 0,
        productName: cartItem.product.name,
        price: cartItem.product.price,
        quantity: cartItem.quantity,
      );
    }).toList();

    final newOrder = OrderModel(
      id: newOrderId,
      userId: userId,
      totalAmount: totalAmount,
      status: 'Diproses',
      shippingAddress: shippingAddress,
      createdAt: DateTime.now(),
      items: orderItems,
    );

    _orders.insert(0, newOrder);

    _isLoading = false;
    notifyListeners();
  }
}