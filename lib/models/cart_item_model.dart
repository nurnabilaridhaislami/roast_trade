import 'product_model.dart';

class CartItemModel {
  final int? id;
  final ProductModel product;
  int quantity;

  CartItemModel({
    this.id,
    required this.product,
    this.quantity = 1,
  });

  int get subtotal => product.price * quantity;
}