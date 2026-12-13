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

  Future<int> createProduct({
    required String name,
    required String category,
    required String origin,
    required String process,
    required String roastLevel,
    required String tastingNotes,
    required int weightGram,
    required int price,
    required int stock,
    required String imageUrl,
    int discountPercent = 0,
  }) => _database.createProduct(
    name: name,
    category: category,
    origin: origin,
    process: process,
    roastLevel: roastLevel,
    tastingNotes: tastingNotes,
    weightGram: weightGram,
    price: price,
    stock: stock,
    imageUrl: imageUrl,
    discountPercent: discountPercent,
  );

  Future<void> updateProduct({
    required int productId,
    required String name,
    required String category,
    required String origin,
    required String process,
    required String roastLevel,
    required String tastingNotes,
    required int weightGram,
    required int price,
    required int stock,
    required String imageUrl,
    int discountPercent = 0,
  }) => _database.updateProduct(
    productId: productId,
    name: name,
    category: category,
    origin: origin,
    process: process,
    roastLevel: roastLevel,
    tastingNotes: tastingNotes,
    weightGram: weightGram,
    price: price,
    stock: stock,
    imageUrl: imageUrl,
    discountPercent: discountPercent,
  );

  Future<void> deleteProduct(int productId) =>
      _database.deleteProduct(productId);

  Future<Set<int>> getFavoriteIds(int userId) async {
    final rows = await _database.getUserFavorites(userId);
    return rows.map((row) => (row['id'] as num).toInt()).toSet();
  }

  Future<void> toggleFavorite(int userId, int productId) {
    return _database.toggleFavorite(userId, productId);
  }
}
