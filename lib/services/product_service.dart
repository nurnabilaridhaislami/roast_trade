import '../models/product_model.dart';
import 'database_helper.dart';

class ProductService {
  final DatabaseHelper _database = DatabaseHelper.instance;

  Future<List<ProductModel>> getAllProducts() async {
    final rows = await _database.getAllProducts();
    return rows.map((row) => ProductModel.fromMap(row)).toList();
  }

  Future<ProductModel?> getProductById(int id) async {
    final row = await _database.getProductById(id);
    return row == null ? null : ProductModel.fromMap(row);
  }

  Future<void> updateDiscount(int productId, int discountPercent) {
    return _database.updateProductDiscount(productId, discountPercent);
  }

  Future<void> updatePrice(int productId, int price) =>
      _database.updateProductPrice(productId, price);

  Future<void> updateStock(int productId, int stock) =>
      _database.updateProductStock(productId, stock);

  Future<Set<int>> getFavoriteIds(int userId) async {
    final rows = await _database.getUserFavorites(userId);
    return rows.map((row) => (row['id'] as num).toInt()).toSet();
  }

  Future<void> toggleFavorite(int userId, int productId) {
    return _database.toggleFavorite(userId, productId);
  }
}
