import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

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
    return openDatabase(
      path,
      version: 4,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE orders ADD COLUMN shipping_cost INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute('''
        CREATE TABLE sessions (
          id INTEGER PRIMARY KEY CHECK (id = 1),
          user_id INTEGER NOT NULL,
          FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
        )
      ''');
      await db.execute(
        'CREATE UNIQUE INDEX IF NOT EXISTS idx_users_phone ON users(phone) WHERE phone IS NOT NULL AND phone != \'\'',
      );
      await db.insert('users', {
        'name': 'Nabila',
        'email': 'nabila@roasttrade.com',
        'password': '123456',
        'phone': '081234567890',
        'address': 'Banjarmasin, Kalimantan Selatan',
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    if (oldVersion < 3) {
      await db.execute(
        "ALTER TABLE users ADD COLUMN role TEXT NOT NULL DEFAULT 'customer'",
      );
      await db.execute(
        'ALTER TABLE products ADD COLUMN discount_percent INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute(
        "ALTER TABLE orders ADD COLUMN payment_status TEXT NOT NULL DEFAULT 'Belum Dibayar'",
      );
      await db.execute(
        'ALTER TABLE orders ADD COLUMN cash_received INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute(
        "UPDATE orders SET payment_status = 'Lunas', cash_received = CAST(total_price AS INTEGER) WHERE status IN ('Dikirim', 'Selesai')",
      );
      await db.execute(
        "UPDATE orders SET status = 'Diproses' WHERE status = 'Menunggu pembayaran'",
      );
      await _seedStaffAccounts(db);
    }
    if (oldVersion < 4) {
      await db.execute(
        'ALTER TABLE products ADD COLUMN is_active INTEGER NOT NULL DEFAULT 1',
      );
      const imageMigrations = {
        'assets/images/espresso_for_milk.png':
            'assets/images/espresso_for_milk.jpeg',
        'assets/images/pattimura.png': 'assets/images/pattimura.jpeg',
        'assets/images/siliwangi.png': 'assets/images/siliwangi.jpeg',
        'assets/images/rancidang_wanoja.png':
            'assets/images/rancidang_wanoja.jpeg',
        'assets/images/flores_bajawa.png': 'assets/images/flores_bajawa.jpeg',
        'assets/images/generative_mix.png': 'assets/images/generative_mix.jpeg',
        'assets/images/regular_mix.png': 'assets/images/regular_mix.jpeg',
        'assets/images/advanced_mix.png': 'assets/images/advanced_mix.jpeg',
        'assets/images/gayo_fullwash.png': 'assets/images/gayo.jpeg',
        'assets/images/procative_mix.png': 'assets/images/procative_mix.jpeg',
        'assets/images/kamojang_natural.png': 'assets/images/kamojang.jpeg',
        'assets/images/gayo_avatara.png': 'assets/images/gayo_avatara.jpeg',
        'assets/images/pangalengan_natural.png':
            'assets/images/pangalengan.jpeg',
        'assets/images/manglayang_karlina.png':
            'assets/images/manglayang_karlina.jpeg',
        'assets/images/crimson_bloom.png': 'assets/images/crimson_bloom.jpeg',
      };
      for (final entry in imageMigrations.entries) {
        await db.update(
          'products',
          {'image_url': entry.value},
          where: 'image_url = ?',
          whereArgs: [entry.key],
        );
      }
    }
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        phone TEXT,
        address TEXT,
        role TEXT NOT NULL DEFAULT 'customer'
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
        image_url TEXT NOT NULL,
        discount_percent INTEGER NOT NULL DEFAULT 0,
        is_active INTEGER NOT NULL DEFAULT 1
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
        shipping_cost INTEGER NOT NULL DEFAULT 0,
        total_price REAL NOT NULL,
        status TEXT NOT NULL,
        payment_status TEXT NOT NULL DEFAULT 'Belum Dibayar',
        cash_received INTEGER NOT NULL DEFAULT 0,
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
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES products (id) ON DELETE CASCADE,
        UNIQUE (user_id, product_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE sessions (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        user_id INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE UNIQUE INDEX idx_users_phone ON users(phone) WHERE phone IS NOT NULL AND phone != \'\'',
    );
    await _seedDummyData(db);
  }

  Future<void> _seedDummyData(Database db) async {
    await db.insert('users', {
      'name': 'Nabila',
      'email': 'nabila@roasttrade.com',
      'password': '123456',
      'phone': '081234567890',
      'address': 'Banjarmasin, Kalimantan Selatan',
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
        'image_url': 'assets/images/espresso_for_milk.jpeg',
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
        'image_url': 'assets/images/pattimura.jpeg',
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
        'image_url': 'assets/images/siliwangi.jpeg',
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
        'image_url': 'assets/images/rancidang_wanoja.jpeg',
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
        'image_url': 'assets/images/flores_bajawa.jpeg',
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
        'image_url': 'assets/images/generative_mix.jpeg',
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
        'image_url': 'assets/images/regular_mix.jpeg',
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
        'image_url': 'assets/images/advanced_mix.jpeg',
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
        'image_url': 'assets/images/gayo.jpeg',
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
        'image_url': 'assets/images/procative_mix.jpeg',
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
        'image_url': 'assets/images/kamojang.jpeg',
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
        'image_url': 'assets/images/gayo_avatara.jpeg',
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
        'image_url': 'assets/images/pangalengan.jpeg',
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
        'image_url': 'assets/images/manglayang_karlina.jpeg',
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
        'image_url': 'assets/images/crimson_bloom.jpeg',
      },
    ];

    for (var product in coffeeProducts) {
      await db.insert('products', product);
    }
    await _seedStaffAccounts(db);
  }

  Future<void> _seedStaffAccounts(Database db) async {
    await db.insert(
      'users',
      {
        'name': 'Admin RoastTrade',
        'email': 'admin@roasttrade.com',
        'password': 'admin123',
        'phone': null,
        'address': '',
        'role': 'admin',
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    await db.insert(
      'users',
      {
        'name': 'Owner RoastTrade',
        'email': 'owner@roasttrade.com',
        'password': 'owner123',
        'phone': null,
        'address': '',
        'role': 'owner',
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<Map<String, Object?>?> loginUser(String identifier) async {
    final db = await instance.database;
    final normalizedIdentifier = identifier.trim();
    final result = await db.query(
      'users',
      where: 'lower(email) = ? OR phone = ?',
      whereArgs: [normalizedIdentifier.toLowerCase(), normalizedIdentifier],
      limit: 1,
    );
    return result.isEmpty ? null : result.first;
  }

  Future<Map<String, Object?>?> getUserByEmail(String email) async {
    final db = await instance.database;
    final cleanEmail = email.trim().toLowerCase();
    final result = await db.query(
      'users',
      where: 'lower(email) = ?',
      whereArgs: [cleanEmail],
      limit: 1,
    );
    return result.isEmpty ? null : result.first;
  }

  Future<int> registerUser(Map<String, Object?> userData) async {
    final db = await instance.database;
    return db.insert('users', userData);
  }

  Future<int> updatePassword(int userId, String passwordHash) async {
    final db = await instance.database;
    return db.update(
      'users',
      {'password': passwordHash},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<int> updateUserProfile(int userId, Map<String, Object?> data) async {
    final db = await instance.database;
    return db.update('users', data, where: 'id = ?', whereArgs: [userId]);
  }

  Future<void> saveSession(int userId) async {
    final db = await instance.database;
    await db.insert('sessions', {
      'id': 1,
      'user_id': userId,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Map<String, Object?>?> getSessionUser() async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT users.* FROM sessions
      INNER JOIN users ON sessions.user_id = users.id
      WHERE sessions.id = 1
      LIMIT 1
    ''');
    return result.isEmpty ? null : result.first;
  }

  Future<void> clearSession() async {
    final db = await instance.database;
    await db.delete('sessions', where: 'id = 1');
  }

  Future<List<Map<String, Object?>>> getAllProducts() async {
    final db = await instance.database;
    return db.query(
      'products',
      where: 'is_active = 1',
      orderBy: 'name COLLATE NOCASE',
    );
  }

  Future<Map<String, Object?>?> getProductById(int productId) async {
    final db = await instance.database;
    final result = await db.query(
      'products',
      where: 'id = ? AND is_active = 1',
      whereArgs: [productId],
      limit: 1,
    );
    return result.isEmpty ? null : result.first;
  }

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
  }) async {
    _validateProductInput(
      name: name,
      category: category,
      origin: origin,
      roastLevel: roastLevel,
      weightGram: weightGram,
      price: price,
      stock: stock,
      discountPercent: discountPercent,
    );
    final db = await instance.database;
    return db.insert('products', {
      'name': name.trim(),
      'category': category.trim(),
      'origin': origin.trim(),
      'process': process.trim().isEmpty ? 'Natural' : process.trim(),
      'roast_level': roastLevel.trim(),
      'tasting_notes': tastingNotes.trim().isEmpty ? '-' : tastingNotes.trim(),
      'weight': '${weightGram}g',
      'price': price,
      'stock': stock,
      'image_url': imageUrl.trim(),
      'discount_percent': discountPercent,
      'is_active': 1,
    });
  }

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
  }) async {
    _validateProductInput(
      name: name,
      category: category,
      origin: origin,
      roastLevel: roastLevel,
      weightGram: weightGram,
      price: price,
      stock: stock,
      discountPercent: discountPercent,
    );
    final db = await instance.database;
    final updated = await db.update(
      'products',
      {
        'name': name.trim(),
        'category': category.trim(),
        'origin': origin.trim(),
        'process': process.trim().isEmpty ? 'Natural' : process.trim(),
        'roast_level': roastLevel.trim(),
        'tasting_notes': tastingNotes.trim().isEmpty ? '-' : tastingNotes.trim(),
        'weight': '${weightGram}g',
        'price': price,
        'stock': stock,
        'image_url': imageUrl.trim(),
        'discount_percent': discountPercent,
      },
      where: 'id = ? AND is_active = 1',
      whereArgs: [productId],
    );
    if (updated != 1) throw Exception('Produk tidak ditemukan.');
  }

  Future<void> deleteProduct(int productId) async {
    final db = await instance.database;
    await db.transaction((txn) async {
      final rows = await txn.query(
        'products',
        columns: ['id'],
        where: 'id = ? AND is_active = 1',
        whereArgs: [productId],
        limit: 1,
      );
      if (rows.isEmpty) throw Exception('Produk tidak ditemukan.');

      await txn.delete(
        'cart_items',
        where: 'product_id = ?',
        whereArgs: [productId],
      );
      await txn.delete(
        'favorites',
        where: 'product_id = ?',
        whereArgs: [productId],
      );

      final orderRefs = await txn.query(
        'order_items',
        columns: ['id'],
        where: 'product_id = ?',
        whereArgs: [productId],
        limit: 1,
      );
      if (orderRefs.isNotEmpty) {
        await txn.update(
          'products',
          {'is_active': 0},
          where: 'id = ?',
          whereArgs: [productId],
        );
      } else {
        await txn.delete('products', where: 'id = ?', whereArgs: [productId]);
      }
    });
  }

  void _validateProductInput({
    required String name,
    required String category,
    required String origin,
    required String roastLevel,
    required int weightGram,
    required int price,
    required int stock,
    required int discountPercent,
  }) {
    if (name.trim().isEmpty) throw Exception('Nama produk wajib diisi.');
    if (category.trim().isEmpty) throw Exception('Kategori wajib diisi.');
    if (origin.trim().isEmpty) throw Exception('Asal kopi wajib diisi.');
    if (roastLevel.trim().isEmpty) throw Exception('Roast level wajib diisi.');
    if (weightGram <= 0) throw Exception('Berat harus lebih dari 0 gram.');
    if (price <= 0) throw Exception('Harga jual harus lebih dari nol.');
    if (stock < 0) throw Exception('Stok tidak boleh kurang dari nol.');
    if (discountPercent < 0 || discountPercent > 100) {
      throw Exception('Diskon harus antara 0% dan 100%.');
    }
  }

  Future<void> updateProductDiscount(
    int productId,
    int discountPercent,
  ) async {
    if (discountPercent < 0 || discountPercent > 100) {
      throw Exception('Diskon harus antara 0% dan 100%.');
    }
    final db = await instance.database;
    final updated = await db.update(
      'products',
      {'discount_percent': discountPercent},
      where: 'id = ?',
      whereArgs: [productId],
    );
    if (updated != 1) throw Exception('Produk tidak ditemukan.');
  }

  Future<void> updateProductPrice(int productId, int price) async {
    if (price <= 0) throw Exception('Harga jual harus lebih dari nol.');
    final db = await instance.database;
    final updated = await db.update(
      'products',
      {'price': price},
      where: 'id = ?',
      whereArgs: [productId],
    );
    if (updated != 1) throw Exception('Produk tidak ditemukan.');
  }

  Future<void> updateProductStock(int productId, int stock) async {
    if (stock < 0) throw Exception('Stok tidak boleh kurang dari nol.');
    final db = await instance.database;
    final updated = await db.update(
      'products',
      {'stock': stock},
      where: 'id = ?',
      whereArgs: [productId],
    );
    if (updated != 1) throw Exception('Produk tidak ditemukan.');
  }

  Future<List<Map<String, Object?>>> getOrdersForReport({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final db = await instance.database;
    final start = DateTime(
      startDate.year,
      startDate.month,
      startDate.day,
    ).toIso8601String();
    final endExclusive = DateTime(
      endDate.year,
      endDate.month,
      endDate.day + 1,
    ).toIso8601String();
    return db.query(
      'orders',
      columns: ['id', 'total_price', 'payment_status'],
      where: 'order_date >= ? AND order_date < ?',
      whereArgs: [start, endExclusive],
      orderBy: 'order_date',
    );
  }

  Future<List<Map<String, Object?>>> getProductsSoldForReport({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final db = await instance.database;
    final start = DateTime(
      startDate.year,
      startDate.month,
      startDate.day,
    ).toIso8601String();
    final endExclusive = DateTime(
      endDate.year,
      endDate.month,
      endDate.day + 1,
    ).toIso8601String();
    return db.rawQuery(
      '''
      SELECT products.id AS product_id, products.name AS product_name,
             SUM(order_items.quantity) AS quantity_sold,
             SUM(order_items.price_at_purchase * order_items.quantity) AS sales_amount
      FROM orders
      INNER JOIN order_items ON orders.id = order_items.order_id
      INNER JOIN products ON order_items.product_id = products.id
      WHERE orders.order_date >= ? AND orders.order_date < ?
      GROUP BY products.id, products.name
      ORDER BY quantity_sold DESC, sales_amount DESC
      ''',
      [start, endExclusive],
    );
  }

  Future<List<Map<String, Object?>>> getProductsByCategory(
    String category,
  ) async {
    final db = await instance.database;
    return db.query(
      'products',
      where: 'category = ? AND is_active = 1',
      whereArgs: [category],
    );
  }

  Future<List<Map<String, Object?>>> searchProducts(String keyword) async {
    final db = await instance.database;
    return db.query(
      'products',
      where: 'is_active = 1 AND (name LIKE ? OR origin LIKE ? OR roast_level LIKE ?)',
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
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

  Future<List<Map<String, Object?>>> getUserFavorites(int userId) async {
    final db = await instance.database;
    return await db.rawQuery(
      '''
      SELECT products.* FROM favorites
      INNER JOIN products ON favorites.product_id = products.id
      WHERE favorites.user_id = ? AND products.is_active = 1
    ''',
      [userId],
    );
  }

  Future<bool> isFavorite(int userId, int productId) async {
    final db = await instance.database;
    final result = await db.query(
      'favorites',
      columns: ['id'],
      where: 'user_id = ? AND product_id = ?',
      whereArgs: [userId, productId],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  Future<int> addToCart(
    int userId,
    int productId,
    String grindType,
    int quantity,
  ) async {
    final db = await instance.database;
    if (quantity <= 0) throw Exception('Jumlah harus lebih dari nol.');
    return db.transaction((txn) async {
      final products = await txn.query(
        'products',
        columns: ['stock'],
        where: 'id = ?',
        whereArgs: [productId],
        limit: 1,
      );
      if (products.isEmpty) throw Exception('Produk tidak ditemukan.');
      final stock = products.first['stock'] as int;
      final existing = await txn.query(
        'cart_items',
        where: 'user_id = ? AND product_id = ? AND grind_type = ?',
        whereArgs: [userId, productId, grindType],
        limit: 1,
      );
      final currentQuantity = existing.isEmpty
          ? 0
          : existing.first['quantity'] as int;
      if (currentQuantity + quantity > stock) {
        throw Exception('Jumlah melebihi stok yang tersedia.');
      }

      if (existing.isNotEmpty) {
        return txn.update(
          'cart_items',
          {'quantity': currentQuantity + quantity},
          where: 'id = ?',
          whereArgs: [existing.first['id']],
        );
      }
      return txn.insert('cart_items', {
        'user_id': userId,
        'product_id': productId,
        'grind_type': grindType,
        'quantity': quantity,
      });
    });
  }

  Future<List<Map<String, Object?>>> getCartByUser(int userId) async {
    final db = await instance.database;
    return db.rawQuery(
      '''
      SELECT cart_items.id AS cart_id, cart_items.quantity, cart_items.grind_type,
             products.id AS id, products.name, products.category, products.origin,
             products.roast_level, products.weight, products.price, products.stock,
             products.tasting_notes, products.image_url, products.discount_percent
      FROM cart_items
      INNER JOIN products ON cart_items.product_id = products.id
      WHERE cart_items.user_id = ?
      ORDER BY cart_items.id
    ''',
      [userId],
    );
  }

  Future<int> updateCartQuantity(
    int userId,
    int cartId,
    int newQuantity,
  ) async {
    final db = await instance.database;
    if (newQuantity <= 0) {
      return db.delete(
        'cart_items',
        where: 'id = ? AND user_id = ?',
        whereArgs: [cartId, userId],
      );
    }
    return db.transaction((txn) async {
      final rows = await txn.rawQuery(
        '''
        SELECT products.stock FROM cart_items
        INNER JOIN products ON cart_items.product_id = products.id
        WHERE cart_items.id = ? AND cart_items.user_id = ?
        ''',
        [cartId, userId],
      );
      if (rows.isEmpty) throw Exception('Produk keranjang tidak ditemukan.');
      if (newQuantity > (rows.first['stock'] as int)) {
        throw Exception('Jumlah melebihi stok yang tersedia.');
      }
      return txn.update(
        'cart_items',
        {'quantity': newQuantity},
        where: 'id = ? AND user_id = ?',
        whereArgs: [cartId, userId],
      );
    });
  }

  Future<int> checkoutOrder({
    required int userId,
    required String shippingAddress,
    required String shippingCourier,
    required String paymentMethod,
    required int shippingCost,
  }) async {
    final db = await instance.database;
    if (shippingAddress.trim().isEmpty) {
      throw Exception('Alamat pengiriman wajib diisi.');
    }
    if (shippingCost < 0) throw Exception('Ongkos kirim tidak valid.');

    return db.transaction((txn) async {
      final cartItems = await txn.rawQuery(
        '''
        SELECT cart_items.product_id, cart_items.grind_type, cart_items.quantity,
               products.name, products.price, products.discount_percent, products.stock
        FROM cart_items
        INNER JOIN products ON cart_items.product_id = products.id
        WHERE cart_items.user_id = ?
        ''',
        [userId],
      );
      if (cartItems.isEmpty) throw Exception('Keranjang masih kosong.');

      var subtotal = 0;
      for (final item in cartItems) {
        final quantity = item['quantity'] as int;
        if (quantity <= 0 || quantity > (item['stock'] as int)) {
          throw Exception('Stok produk ${item['name']} tidak mencukupi.');
        }
        final price = (item['price'] as num).toInt();
        final discountPercent =
            (item['discount_percent'] as num?)?.toInt() ?? 0;
        subtotal += (price * (100 - discountPercent) / 100).round() * quantity;
      }

      final orderId = await txn.insert('orders', {
        'user_id': userId,
        'order_date': DateTime.now().toIso8601String(),
        'shipping_address': shippingAddress.trim(),
        'shipping_courier': shippingCourier,
        'payment_method': paymentMethod,
        'discount_amount': 0,
        'shipping_cost': shippingCost,
        'total_price': subtotal + shippingCost,
        'status': 'Diproses',
        'payment_status': 'Belum Dibayar',
        'cash_received': 0,
      });

      for (final item in cartItems) {
        final productId = item['product_id'] as int;
        final quantity = item['quantity'] as int;
        await txn.insert('order_items', {
          'order_id': orderId,
          'product_id': productId,
          'grind_type': item['grind_type'],
          'quantity': quantity,
          'price_at_purchase':
              (((item['price'] as num).toInt() *
                          (100 -
                              ((item['discount_percent'] as num?)?.toInt() ??
                                  0))) /
                      100)
                  .round(),
        });
        final updated = await txn.rawUpdate(
          'UPDATE products SET stock = stock - ? WHERE id = ? AND stock >= ?',
          [quantity, productId, quantity],
        );
        if (updated != 1) {
          throw Exception('Stok produk ${item['name']} berubah. Coba lagi.');
        }
      }
      await txn.delete('cart_items', where: 'user_id = ?', whereArgs: [userId]);
      return orderId;
    });
  }

  Future<List<Map<String, Object?>>> getUserOrders(int userId) async {
    final db = await instance.database;
    return db.rawQuery(
      '''
      SELECT id, user_id, order_date AS created_at, shipping_address,
             total_price AS total_amount, status, shipping_cost,
             shipping_courier, payment_method, payment_status, cash_received
      FROM orders WHERE user_id = ? ORDER BY id DESC
      ''',
      [userId],
    );
  }

  Future<List<Map<String, Object?>>> getAllOrders() async {
    final db = await instance.database;
    return db.rawQuery('''
      SELECT orders.id, orders.user_id, users.name AS customer_name,
             orders.order_date AS created_at, orders.shipping_address,
             orders.total_price AS total_amount, orders.status,
             orders.shipping_cost, orders.shipping_courier,
             orders.payment_method, orders.payment_status, orders.cash_received
      FROM orders
      INNER JOIN users ON orders.user_id = users.id
      ORDER BY orders.id DESC
    ''');
  }

  Future<void> updateOrderStatus(int orderId, String status) async {
    const allowedStatuses = {'Diproses', 'Dikirim', 'Selesai'};
    if (!allowedStatuses.contains(status)) {
      throw Exception('Status pesanan tidak valid.');
    }
    final db = await instance.database;
    await db.transaction((txn) async {
      final rows = await txn.query(
        'orders',
        columns: ['status'],
        where: 'id = ?',
        whereArgs: [orderId],
        limit: 1,
      );
      if (rows.isEmpty) throw Exception('Pesanan tidak ditemukan.');
      if (rows.first['status'] == 'Selesai') {
        throw Exception(
          'Status pesanan yang sudah selesai tidak dapat diubah lagi.',
        );
      }
      await txn.update(
        'orders',
        {'status': status},
        where: 'id = ?',
        whereArgs: [orderId],
      );
    });
  }

  Future<int> submitCashPayment({
    required int orderId,
    required int cashReceived,
  }) async {
    if (cashReceived < 0) throw Exception('Nominal uang tidak valid.');
    final db = await instance.database;
    return db.transaction((txn) async {
      final rows = await txn.query(
        'orders',
        columns: ['total_price', 'payment_status'],
        where: 'id = ?',
        whereArgs: [orderId],
        limit: 1,
      );
      if (rows.isEmpty) throw Exception('Pesanan tidak ditemukan.');
      if (rows.first['payment_status'] != 'Belum Dibayar') {
        throw Exception('Pembayaran pesanan ini sudah dikirim.');
      }
      final total = (rows.first['total_price'] as num).toInt();
      if (cashReceived < total) {
        throw Exception('Uang yang dibayarkan masih kurang.');
      }
      await txn.update(
        'orders',
        {
          'payment_status': 'Menunggu Verifikasi',
          'cash_received': cashReceived,
        },
        where: 'id = ?',
        whereArgs: [orderId],
      );
      return cashReceived - total;
    });
  }

  Future<void> verifyCashPayment(int orderId) async {
    final db = await instance.database;
    await db.transaction((txn) async {
      final rows = await txn.query(
        'orders',
        columns: ['total_price', 'cash_received', 'payment_status'],
        where: 'id = ?',
        whereArgs: [orderId],
        limit: 1,
      );
      if (rows.isEmpty) throw Exception('Pesanan tidak ditemukan.');
      if (rows.first['payment_status'] != 'Menunggu Verifikasi') {
        throw Exception('Pembayaran belum siap diverifikasi.');
      }
      final total = (rows.first['total_price'] as num).toInt();
      final received = (rows.first['cash_received'] as num).toInt();
      if (received < total) {
        throw Exception('Nominal uang yang diterima belum mencukupi.');
      }
      await txn.update(
        'orders',
        {'payment_status': 'Lunas'},
        where: 'id = ? AND payment_status = ?',
        whereArgs: [orderId, 'Menunggu Verifikasi'],
      );
    });
  }

  Future<List<Map<String, Object?>>> getOrderDetails(int orderId) async {
    final db = await instance.database;
    return db.rawQuery(
      '''
      SELECT order_items.id, order_items.order_id, order_items.product_id,
             order_items.grind_type, order_items.quantity,
             order_items.price_at_purchase AS price,
             products.name AS product_name, products.image_url
      FROM order_items
      INNER JOIN products ON order_items.product_id = products.id
      WHERE order_items.order_id = ?
      ORDER BY order_items.id
    ''',
      [orderId],
    );
  }
}
