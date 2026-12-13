import 'product_model.dart';

class CartItemModel {
  final int? id;
  final ProductModel product;
  final String grindType;
  int quantity;

  CartItemModel({
    this.id,
    required this.product,
    this.grindType = 'Whole Bean',
    this.quantity = 1,
  });

  int get subtotal => product.discountedPrice * quantity;
}