import 'package:flutter/material.dart';

import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import '../services/database_helper.dart';

class CartProvider extends ChangeNotifier {
  final DatabaseHelper _database = DatabaseHelper.instance;
  final List<CartItemModel> _items = [];
  int? _userId;
  bool _isLoading = false;
  String? _errorMessage;

  List<CartItemModel> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get totalItems => _items.fold(0, (total, item) => total + item.quantity);

  int get totalPrice => _items.fold(0, (total, item) => total + item.subtotal);

  Future<void> loadCart(int userId) async {
    if (_userId != userId) _items.clear();
    _userId = userId;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final rows = await _database.getCartByUser(userId);
      _items
        ..clear()
        ..addAll(
          rows.map(
            (row) => CartItemModel(
              id: (row['cart_id'] as num).toInt(),
              product: ProductModel.fromMap(row),
              grindType: row['grind_type'] as String,
              quantity: (row['quantity'] as num).toInt(),
            ),
          ),
        );
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addToCart(
    ProductModel product, {
    String grindType = 'Whole Bean',
    int quantity = 1,
  }) async {
    final userId = _userId;
    final productId = product.id;
    if (userId == null || productId == null) {
      throw Exception('Silakan masuk untuk menambahkan produk ke keranjang.');
    }
    await _database.addToCart(userId, productId, grindType, quantity);
    await loadCart(userId);
  }

  Future<void> updateQuantity(CartItemModel item, int quantity) async {
    final userId = _userId;
    final cartId = item.id;
    if (userId == null || cartId == null) {
      throw Exception('Data keranjang tidak valid.');
    }
    await _database.updateCartQuantity(userId, cartId, quantity);
    await loadCart(userId);
  }

  Future<void> removeFromCart(CartItemModel item) => updateQuantity(item, 0);

  Future<void> clearCart() async {
    final userId = _userId;
    if (userId == null) return;
    final rows = List<CartItemModel>.of(_items);
    for (final item in rows) {
      if (item.id != null) {
        await _database.updateCartQuantity(userId, item.id!, 0);
      }
    }
    await loadCart(userId);
  }

  void resetForLogout() {
    _userId = null;
    _items.clear();
    _errorMessage = null;
    notifyListeners();
  }
}
