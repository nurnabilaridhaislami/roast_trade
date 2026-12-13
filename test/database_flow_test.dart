import 'package:flutter_test/flutter_test.dart';
import 'package:roast_trade/services/auth_service.dart';
import 'package:roast_trade/services/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('akun dan sesi tersimpan, profil dapat diperbarui, logout menghapus sesi', () async {
    final service = AuthService();
    final user = await service.register(
      name: 'Test Account',
      email: 'account-${DateTime.now().microsecondsSinceEpoch}@example.com',
      password: 'rahasia123',
      phone:
          '08${DateTime.now().microsecondsSinceEpoch.toString().substring(3, 13)}',
      address: 'Alamat awal',
    );
    expect(user.role, 'customer');
    final database = DatabaseHelper.instance;
    final storedUser = await database.loginUser(user.email);

    expect(storedUser!['password'], isNot('rahasia123'));
    expect(storedUser['password'], startsWith('pbkdf2\$'));
    expect((await service.restoreSession())?.id, user.id);

    await service.updateProfile(
      userId: user.id,
      name: 'Nama Baru',
      email: user.email,
      phone: user.phone,
      address: 'Alamat baru',
    );
    expect((await service.restoreSession())?.address, 'Alamat baru');

    await service.logout();
    expect(await service.restoreSession(), isNull);
  });

  test(
    'checkout menyimpan pesanan, mengurangi stok, dan mengosongkan cart',
    () async {
      final service = AuthService();
      final user = await service.register(
        name: 'Test Checkout',
        email: 'checkout-${DateTime.now().microsecondsSinceEpoch}@example.com',
        password: 'rahasia123',
      );
      final database = DatabaseHelper.instance;
      final product = (await database.getAllProducts()).first;
      final productId = (product['id'] as num).toInt();
      final originalStock = (product['stock'] as num).toInt();
      final quantity = originalStock >= 2 ? 2 : 1;
      final db = await database.database;

      await database.addToCart(user.id, productId, 'Whole Bean', quantity);
      try {
        final orderId = await database.checkoutOrder(
          userId: user.id,
          shippingAddress: 'Jalan Kopi No. 1',
          shippingCourier: 'JNE Regular',
          paymentMethod: 'Transfer Bank',
          shippingCost: 15000,
        );

        final orders = await database.getUserOrders(user.id);
        final order = orders.singleWhere((row) => row['id'] == orderId);
        final orderItems = await database.getOrderDetails(orderId);
        final updatedProduct = await database.getProductById(productId);
        final cart = await database.getCartByUser(user.id);

        expect(
          (order['total_amount'] as num).toInt(),
          (product['price'] as num).toInt() * quantity + 15000,
        );
        expect(orderItems.single['quantity'], quantity);
        expect(updatedProduct!['stock'], originalStock - quantity);
        expect(cart, isEmpty);
      } finally {
        await db.update(
          'products',
          {'stock': originalStock},
          where: 'id = ?',
          whereArgs: [productId],
        );
      }
    },
  );

  test('checkout menolak stok yang berubah dan mempertahankan cart', () async {
    final service = AuthService();
    final user = await service.register(
      name: 'Test Stock',
      email: 'stock-${DateTime.now().microsecondsSinceEpoch}@example.com',
      password: 'rahasia123',
    );
    final database = DatabaseHelper.instance;
    final product = (await database.getAllProducts()).first;
    final productId = (product['id'] as num).toInt();
    final originalStock = (product['stock'] as num).toInt();
    final db = await database.database;

    await database.addToCart(user.id, productId, 'Whole Bean', 1);
    await db.update(
      'products',
      {'stock': 0},
      where: 'id = ?',
      whereArgs: [productId],
    );
    try {
      await expectLater(
        database.checkoutOrder(
          userId: user.id,
          shippingAddress: 'Jalan Kopi No. 1',
          shippingCourier: 'JNE Regular',
          paymentMethod: 'Transfer Bank',
          shippingCost: 15000,
        ),
        throwsA(isA<Exception>()),
      );
      expect(await database.getCartByUser(user.id), isNotEmpty);
    } finally {
      await db.update(
        'products',
        {'stock': originalStock},
        where: 'id = ?',
        whereArgs: [productId],
      );
    }
  });

  test(
    'diskon diterapkan dan pembayaran tunai dihitung sebelum admin verifikasi',
    () async {
      final service = AuthService();
      final user = await service.register(
        name: 'Test Cash Payment',
        email: 'cash-${DateTime.now().microsecondsSinceEpoch}@example.com',
        password: 'rahasia123',
      );
      final database = DatabaseHelper.instance;
      final product = (await database.getAllProducts()).first;
      final productId = (product['id'] as num).toInt();
      final originalStock = (product['stock'] as num).toInt();
      final originalDiscount = (product['discount_percent'] as num).toInt();
      final db = await database.database;

      await database.updateProductDiscount(productId, 20);
      await database.addToCart(user.id, productId, 'Whole Bean', 1);
      try {
        final orderId = await database.checkoutOrder(
          userId: user.id,
          shippingAddress: 'Jalan Kopi No. 2',
          shippingCourier: 'JNE Regular',
          paymentMethod: 'Tunai',
          shippingCost: 15000,
        );
        final order = (await database.getUserOrders(user.id)).singleWhere(
          (row) => row['id'] == orderId,
        );
        final expectedTotal =
            ((product['price'] as num).toInt() * 80 / 100).round() + 15000;
        final today = DateTime.now();
        final reportOrders = await database.getOrdersForReport(
          startDate: DateTime(today.year, today.month, today.day),
          endDate: today,
        );
        final soldProducts = await database.getProductsSoldForReport(
          startDate: DateTime(today.year, today.month, today.day),
          endDate: today,
        );

        expect(order['total_amount'], expectedTotal);
        expect(order['payment_status'], 'Belum Dibayar');
        expect(reportOrders.any((row) => row['id'] == orderId), isTrue);
        expect(
          soldProducts.any((row) => row['product_id'] == productId),
          isTrue,
        );
        await expectLater(
          database.submitCashPayment(
            orderId: orderId,
            cashReceived: expectedTotal - 1,
          ),
          throwsA(isA<Exception>()),
        );
        expect(
          await database.submitCashPayment(
            orderId: orderId,
            cashReceived: expectedTotal + 5000,
          ),
          5000,
        );

        final pendingOrder = (await database.getUserOrders(user.id)).single;
        expect(pendingOrder['payment_status'], 'Menunggu Verifikasi');
        await database.verifyCashPayment(orderId);
        final paidOrder = (await database.getUserOrders(user.id)).single;
        expect(paidOrder['payment_status'], 'Lunas');
        expect(paidOrder['cash_received'], expectedTotal + 5000);
      } finally {
        await db.update(
          'products',
          {'stock': originalStock, 'discount_percent': originalDiscount},
          where: 'id = ?',
          whereArgs: [productId],
        );
      }
    },
  );

  test('harga jual dan stok produk dapat diperbarui dengan validasi', () async {
    final database = DatabaseHelper.instance;
    final product = (await database.getAllProducts()).first;
    final productId = (product['id'] as num).toInt();
    final originalPrice = (product['price'] as num).toInt();
    final originalStock = (product['stock'] as num).toInt();
    final db = await database.database;

    try {
      await database.updateProductPrice(productId, originalPrice + 1000);
      await database.updateProductStock(productId, originalStock + 2);
      final updated = await database.getProductById(productId);
      expect(updated!['price'], originalPrice + 1000);
      expect(updated['stock'], originalStock + 2);
      await expectLater(
        database.updateProductPrice(productId, 0),
        throwsA(isA<Exception>()),
      );
      await expectLater(
        database.updateProductStock(productId, -1),
        throwsA(isA<Exception>()),
      );
    } finally {
      await db.update(
        'products',
        {'price': originalPrice, 'stock': originalStock},
        where: 'id = ?',
        whereArgs: [productId],
      );
    }
  });

  test('akun demo staf memiliki peran terpisah dari customer', () async {
    final database = DatabaseHelper.instance;
    final admin = await database.loginUser('admin@roasttrade.com');
    final owner = await database.loginUser('owner@roasttrade.com');

    expect(admin!['role'], 'admin');
    expect(owner!['role'], 'owner');
  });
}
