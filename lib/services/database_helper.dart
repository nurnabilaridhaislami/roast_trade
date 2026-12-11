import 'dart:async';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('kopiuas.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        phone TEXT,
        address TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        origin TEXT NOT NULL,
        process TEXT NOT NULL,
        roast_level TEXT NOT NULL,
        tasting_notes TEXT NOT NULL,
        weight TEXT NOT NULL,
        price REAL NOT NULL,
        stock INTEGER NOT NULL,
        image_url TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE cart_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        grind_type TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id),
        FOREIGN KEY (product_id) REFERENCES products (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        order_date TEXT NOT NULL,
        shipping_address TEXT NOT NULL,
        shipping_courier TEXT NOT NULL,
        payment_method TEXT NOT NULL,
        discount_amount REAL NOT NULL DEFAULT 0,
        total_price REAL NOT NULL,
        status TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        grind_type TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        price_at_purchase REAL NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (id),
        FOREIGN KEY (product_id) REFERENCES products (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id),
        FOREIGN KEY (product_id) REFERENCES products (id)
      )
    ''');

    await _seedDummyData(db);
  }

  Future<void> _seedDummyData(Database db) async {
    await db.insert('users', {
      'name': 'User KopiUAS',
      'email': 'kopiuas@gmail.com',
      'password': '123456',
      'phone': '081200000000',
      'address': 'Banjarmasin',
    });

    final coffeeProducts = [
      {
        'name': 'Espresso For Milk',
        'category': 'House Blend',
        'origin': '70% Gayo Natural, 30% Flores Bajawa',
        'process': 'Natural & Honey Blend',
        'roast_level': 'Medium Roast',
        'tasting_notes':
            'Rich Chocolate, Caramel, Creamy Body (Khusus Kopi Susu)',
        'weight': '1kg',
        'price': 250000,
        'stock': 30,
        'image_url': 'assets/images/espresso_for_milk.png',
      },
      {
        'name': 'Pattimura',
        'category': 'House Blend',
        'origin': '80% Robusta, 20% Arabica',
        'process': 'Natural Blend',
        'roast_level': 'Medium to Dark',
        'tasting_notes': 'Dark Chocolate, Caramel, Kopi Ringan & Crema Tebal',
        'weight': '1kg',
        'price': 195000,
        'stock': 40,
        'image_url': 'assets/images/pattimura.png',
      },
      {
        'name': 'Siliwangi',
        'category': 'House Blend',
        'origin': '70% Robusta, 30% Gayo Natural',
        'process': 'Natural Blend',
        'roast_level': 'Dark Roast',
        'tasting_notes': 'Dark Chocolate, Bold Body, Kopi Tebal & Low Acidity',
        'weight': '1kg',
        'price': 195000,
        'stock': 35,
        'image_url': 'assets/images/siliwangi.png',
      },
      {
        'name': 'Rancidang Wanoja',
        'category': 'Arabica',
        'origin': 'Rancidang, Pangalengan - Jawa Barat',
        'process': 'Small Bean Anaerobic',
        'roast_level': 'Light to Medium',
        'tasting_notes': 'Tropical Fruits, Berry, Floral, Sweet Complex',
        'weight': '1kg',
        'price': 400000,
        'stock': 20,
        'image_url': 'assets/images/rancidang_wanoja.png',
      },
      {
        'name': 'Flores Bajawa',
        'category': 'Arabica',
        'origin': 'Bajawa, Ngada - Flores NTT',
        'process': 'Honey',
        'roast_level': 'Medium',
        'tasting_notes': 'Honey, Brown Sugar, Nutty, Mild Citrus',
        'weight': '1kg',
        'price': 350000,
        'stock': 25,
        'image_url': 'assets/images/flores_bajawa.png',
      },
      {
        'name': 'Generative Mix',
        'category': 'Arabica',
        'origin': '100% Arabica House Blend',
        'process': 'Washed & Natural Blend',
        'roast_level': 'Medium',
        'tasting_notes': 'Sweet Cinnamon, Spices, Refreshing Citrusy Acidity',
        'weight': '1kg',
        'price': 305000,
        'stock': 28,
        'image_url': 'assets/images/generative_mix.png',
      },
      {
        'name': 'Regular Mix',
        'category': 'Arabica',
        'origin': '100% Arabica House Blend',
        'process': 'Fullwash Blend',
        'roast_level': 'Medium',
        'tasting_notes': 'Dominant Chocolate, Sweet, Low Acidity',
        'weight': '1kg',
        'price': 305000,
        'stock': 32,
        'image_url': 'assets/images/regular_mix.png',
      },
      {
        'name': 'Advanced Mix',
        'category': 'Arabica',
        'origin': '100% Arabica House Blend',
        'process': 'Natural & Honey Blend',
        'roast_level': 'Light to Medium',
        'tasting_notes': 'Intense Red Fruit, Dominant Citrus Acidity',
        'weight': '1kg',
        'price': 305000,
        'stock': 24,
        'image_url': 'assets/images/advanced_mix.png',
      },
      {
        'name': 'Gayo Fullwash',
        'category': 'Arabica',
        'origin': 'Aceh Gayo, Sumatera Utara',
        'process': 'Fullwash',
        'roast_level': 'Medium',
        'tasting_notes': 'Clean Body, Herbal, Lemon Citrus, Dark Chocolate',
        'weight': '1kg',
        'price': 315000,
        'stock': 30,
        'image_url': 'assets/images/gayo_fullwash.png',
      },
      {
        'name': 'Procative Mix',
        'category': 'Arabica',
        'origin': '100% Arabica House Blend',
        'process': 'Natural Process Blend',
        'roast_level': 'Light to Medium',
        'tasting_notes': 'Sweet Taste, Dominated Red Fruit Flavor',
        'weight': '1kg',
        'price': 305000,
        'stock': 22,
        'image_url': 'assets/images/procative_mix.png',
      },
      {
        'name': 'Kamojang Natural',
        'category': 'Arabica',
        'origin': 'Kamojang, Garut - Jawa Barat',
        'process': 'Natural',
        'roast_level': 'Medium',
        'tasting_notes': 'Jackfruit, Ripe Berry, Sweet Caramel',
        'weight': '1kg',
        'price': 315000,
        'stock': 20,
        'image_url': 'assets/images/kamojang_natural.png',
      },
      {
        'name': 'Gayo Avatara',
        'category': 'Arabica',
        'origin': 'Aceh Gayo (1.600 MDPL) - Specialty',
        'process': 'Anaerobic Natural (5 Days)',
        'roast_level': 'Light to Medium',
        'tasting_notes': 'Winey, Ripe Berry, Floral, Dark Cocoa',
        'weight': '1kg',
        'price': 375000,
        'stock': 18,
        'image_url': 'assets/images/gayo_avatara.png',
      },
      {
        'name': 'Pangalengan Natural',
        'category': 'Arabica',
        'origin': 'Pangalengan, Bandung - Jawa Barat',
        'process': 'Natural',
        'roast_level': 'Medium',
        'tasting_notes': 'Blueberry, Sweet Citrus, Honey Sweetness',
        'weight': '1kg',
        'price': 315000,
        'stock': 25,
        'image_url': 'assets/images/pangalengan_natural.png',
      },
      {
        'name': 'Manglayang Karlina',
        'category': 'Arabica',
        'origin': 'Gunung Manglayang, Jawa Barat - Specialty',
        'process': 'Natural',
        'roast_level': 'Light to Medium',
        'tasting_notes': 'White Floral, Peach, Sweet Caramelized Sugar',
        'weight': '1kg',
        'price': 375000,
        'stock': 15,
        'image_url': 'assets/images/manglayang_karlina.png',
      },
      {
        'name': 'Crimson Bloom',
        'category': 'Arabica',
        'origin': 'International - Local Arabica Mix',
        'process': 'Washed & Natural Blend',
        'roast_level': 'Medium',
        'tasting_notes':
            'Well-Balanced, Versatile Espresso, Sweet Berry & Cocoa',
        'weight': '1kg',
        'price': 425000,
        'stock': 20,
        'image_url': 'assets/images/crimson_bloom.png',
      },
    ];

    for (var product in coffeeProducts) {
      await db.insert('products', product);
    }
  }

  Future loginUser(String email, String password) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<int> registerUser(Map<String, dynamic> userData) async {
    final db = await instance.database;
    return await db.insert('users', userData);
  }

  Future<int> updateUserProfile(int userId, Map<String, dynamic> data) async {
    final db = await instance.database;
    return await db.update('users', data, where: 'id = ?', whereArgs: [userId]);
  }

  Future<List> getAllProducts() async {
    final db = await instance.database;
    return await db.query('products');
  }

  Future<List> getProductsByCategory(String category) async {
    final db = await instance.database;
    return await db.query(
      'products',
      where: 'category = ?',
      whereArgs: [category],
    );
  }

  Future<List> searchProducts(String keyword) async {
    final db = await instance.database;
    return await db.query(
      'products',
      where: 'name LIKE ? OR origin LIKE ? OR roast_level LIKE ?',
      whereArgs: ['%$keyword%', '%$keyword%', '%$keyword%'],
    );
  }

  Future<void> toggleFavorite(int userId, int productId) async {
    final db = await instance.database;
    final existing = await db.query(
      'favorites',
      where: 'user_id = ? AND product_id = ?',
      whereArgs: [userId, productId],
    );
    if (existing.isNotEmpty) {
      await db.delete(
        'favorites',
        where: 'user_id = ? AND product_id = ?',
        whereArgs: [userId, productId],
      );
    } else {
      await db.insert('favorites', {
        'user_id': userId,
        'product_id': productId,
      });
    }
  }

  Future<List> getUserFavorites(int userId) async {
    final db = await instance.database;
    return await db.rawQuery(
      '''
      SELECT products.* FROM favorites
      INNER JOIN products ON favorites.product_id = products.id
      WHERE favorites.user_id = ?
    ''',
      [userId],
    );
  }

  Future<int> addToCart(
    int userId,
    int productId,
    String grindType,
    int quantity,
  ) async {
    final db = await instance.database;
    final existing = await db.query(
      'cart_items',
      where: 'user_id = ? AND product_id = ? AND grind_type = ?',
      whereArgs: [userId, productId, grindType],
    );

    if (existing.isNotEmpty) {
      final newQty = (existing.first['quantity'] as int) + quantity;
      return await db.update(
        'cart_items',
        {'quantity': newQty},
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    }

    return await db.insert('cart_items', {
      'user_id': userId,
      'product_id': productId,
      'grind_type': grindType,
      'quantity': quantity,
    });
  }

  Future<List> getCartByUser(int userId) async {
    final db = await instance.database;
    return await db.rawQuery(
      '''
      SELECT cart_items.id, cart_items.product_id, cart_items.quantity, cart_items.grind_type,
             products.name, products.category, products.price, products.weight, products.image_url
      FROM cart_items
      INNER JOIN products ON cart_items.product_id = products.id
      WHERE cart_items.user_id = ?
    ''',
      [userId],
    );
  }

  Future<int> updateCartQuantity(int cartId, int newQuantity) async {
    final db = await instance.database;
    if (newQuantity <= 0) {
      return await db.delete(
        'cart_items',
        where: 'id = ?',
        whereArgs: [cartId],
      );
    }
    return await db.update(
      'cart_items',
      {'quantity': newQuantity},
      where: 'id = ?',
      whereArgs: [cartId],
    );
  }

  Future<int> checkoutOrder({
    required int userId,
    required String shippingAddress,
    required String shippingCourier,
    required String paymentMethod,
    required double discountAmount,
    required double totalPrice,
    required List cartItems,
  }) async {
    final db = await instance.database;

    final orderId = await db.insert('orders', {
      'user_id': userId,
      'order_date': DateTime.now().toIso8601String(),
      'shipping_address': shippingAddress,
      'shipping_courier': shippingCourier,
      'payment_method': paymentMethod,
      'discount_amount': discountAmount,
      'total_price': totalPrice,
      'status': 'Sedang Diproses',
    });

    for (var item in cartItems) {
      await db.insert('order_items', {
        'order_id': orderId,
        'product_id': item['product_id'],
        'grind_type': item['grind_type'],
        'quantity': item['quantity'],
        'price_at_purchase': item['price'],
      });

      await db.rawUpdate('UPDATE products SET stock = stock - ? WHERE id = ?', [
        item['quantity'],
        item['product_id'],
      ]);
    }

    await db.delete('cart_items', where: 'user_id = ?', whereArgs: [userId]);

    return orderId;
  }

  Future<List> getUserOrders(int userId) async {
    final db = await instance.database;
    return await db.query(
      'orders',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
  }

  Future<List> getOrderDetails(int orderId) async {
    final db = await instance.database;
    return await db.rawQuery(
      '''
      SELECT order_items.*, products.name, products.image_url, products.weight
      FROM order_items
      INNER JOIN products ON order_items.product_id = products.id
      WHERE order_items.order_id = ?
    ''',
      [orderId],
    );
  }
}
