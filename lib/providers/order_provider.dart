import 'package:flutter/material.dart';

import '../models/order_item_model.dart';
import '../models/order_model.dart';
import '../services/database_helper.dart';

class OrderProvider extends ChangeNotifier {
  final DatabaseHelper _database = DatabaseHelper.instance;
  List<OrderModel> _orders = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<OrderModel> get orders => List.unmodifiable(_orders);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadOrders(int userId) async {
    _orders = [];
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final rows = await _database.getUserOrders(userId);
      _orders = await Future.wait(
        rows.map((row) async {
          final orderId = (row['id'] as num).toInt();
          final itemRows = await _database.getOrderDetails(orderId);
          final items = itemRows
              .map((item) => OrderItemModel.fromMap(item))
              .toList();
          return OrderModel.fromMap(row, items: items);
        }),
      );
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<int> createOrder({
    required int userId,
    required String shippingAddress,
    required String shippingCourier,
    required String paymentMethod,
    required int shippingCost,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final orderId = await _database.checkoutOrder(
        userId: userId,
        shippingAddress: shippingAddress,
        shippingCourier: shippingCourier,
        paymentMethod: paymentMethod,
        shippingCost: shippingCost,
      );
      await loadOrders(userId);
      return orderId;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadAllOrders() async {
    _orders = [];
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final rows = await _database.getAllOrders();
      _orders = await Future.wait(
        rows.map((row) async {
          final orderId = (row['id'] as num).toInt();
          final itemRows = await _database.getOrderDetails(orderId);
          final items = itemRows
              .map((item) => OrderItemModel.fromMap(item))
              .toList();
          return OrderModel.fromMap(row, items: items);
        }),
      );
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<int> submitCashPayment({
    required int orderId,
    required int cashReceived,
    int? userId,
  }) async {
    final change = await _database.submitCashPayment(
      orderId: orderId,
      cashReceived: cashReceived,
    );
    if (userId != null) {
      await loadOrders(userId);
    } else {
      await loadAllOrders();
    }
    return change;
  }

  Future<void> verifyCashPayment(int orderId) async {
    await _database.verifyCashPayment(orderId);
    await loadAllOrders();
  }

  Future<void> updateOrderStatus(int orderId, String status) async {
    await _database.updateOrderStatus(orderId, status);
    await loadAllOrders();
  }
}
