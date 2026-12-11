import 'package:flutter/material.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItemModel> _items = [];

  List<CartItemModel> get items => _items;

  int get totalItems {
    int total = 0;
    for (final item in _items) {
      total += item.quantity;
    }
    return total;
  }

  int get totalPrice {
    int total = 0;
    for (final item in _items) {
      total += item.subtotal;
    }
    return total;
  }

  void addToCart(ProductModel product, {int quantity = 1}) {
    final index = _items.indexWhere((item) => item.product.id == product.id);

    if (index != -1) {
      final newQty = _items[index].quantity + quantity;
      if (newQty <= product.stock) {
        _items[index].quantity = newQty;
      } else {
        _items[index].quantity = product.stock;
      }
    } else {
      final safeQty = quantity <= product.stock ? quantity : product.stock;
      if (safeQty > 0) {
        _items.add(CartItemModel(product: product, quantity: safeQty));
      }
    }
    notifyListeners();
  }

  void increaseQuantity(int productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index != -1 && _items[index].quantity < _items[index].product.stock) {
      _items[index].quantity++;
      notifyListeners();
    }
  }

  void decreaseQuantity(int productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  void removeFromCart(int productId) {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}