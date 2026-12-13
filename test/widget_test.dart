import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:roast_trade/providers/auth_provider.dart';
import 'package:roast_trade/providers/cart_provider.dart';
import 'package:roast_trade/providers/order_provider.dart';
import 'package:roast_trade/providers/product_provider.dart';
import 'package:roast_trade/screens/cart_screen.dart';
import 'package:roast_trade/screens/login_screen.dart';
import 'package:roast_trade/services/auth_service.dart';
import 'package:roast_trade/services/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Widget _loginApp() {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(create: (_) => ProductProvider()),
      ChangeNotifierProvider(create: (_) => CartProvider()),
      ChangeNotifierProvider(create: (_) => OrderProvider()),
    ],
    child: const MaterialApp(home: LoginScreen()),
  );
}

Widget _cartApp(AuthProvider authProvider, CartProvider cartProvider) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: authProvider),
      ChangeNotifierProvider.value(value: cartProvider),
    ],
    child: const MaterialApp(home: CartScreen()),
  );
}

Future<void> _enterCredentials(
  WidgetTester tester, {
  required String identifier,
  required String password,
}) async {
  await tester.enterText(find.byType(TextField).at(0), identifier);
  await tester.enterText(find.byType(TextField).at(1), password);
  await tester.ensureVisible(find.text('Masuk'));
  final context = tester.element(find.byType(LoginScreen));
  final auth = Provider.of<AuthProvider>(context, listen: false);
  final products = Provider.of<ProductProvider>(context, listen: false);
  await tester.tap(find.text('Masuk'));
  await tester.pump();
  await tester.runAsync(() async {
    final timeout = DateTime.now().add(const Duration(seconds: 10));
    while (auth.isLoading && DateTime.now().isBefore(timeout)) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
  });
  expect(auth.isLoading, isFalse);
  await tester.pump(const Duration(milliseconds: 500));
  await tester.runAsync(() async {
    final timeout = DateTime.now().add(const Duration(seconds: 10));
    while (products.isLoading && DateTime.now().isBefore(timeout)) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
  });
  expect(products.isLoading, isFalse);
  await tester.pump();
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('login dengan email membuka dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_loginApp());

    await _enterCredentials(
      tester,
      identifier: 'nabila@roasttrade.com',
      password: '123456',
    );
    expect(find.text('Beranda / Katalog'), findsOneWidget);
  });

  testWidgets('login dengan nomor HP membuka dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_loginApp());

    await _enterCredentials(
      tester,
      identifier: '081234567890',
      password: '123456',
    );
    expect(find.text('Beranda / Katalog'), findsOneWidget);
  });

  testWidgets('kredensial salah menampilkan notifikasi gagal login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_loginApp());

    await _enterCredentials(
      tester,
      identifier: 'nabila@roasttrade.com',
      password: 'salah',
    );

    expect(find.text('Email/no handphone/kata sandi salah'), findsOneWidget);
  });

  testWidgets('login akun admin membuka panel admin', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_loginApp());

    await _enterCredentials(
      tester,
      identifier: 'admin@roasttrade.com',
      password: 'admin123',
    );

    expect(find.text('Panel Admin'), findsOneWidget);
    expect(find.text('Kelola diskon produk'), findsOneWidget);
  });

  testWidgets('login akun owner membuka panel owner', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_loginApp());

    await _enterCredentials(
      tester,
      identifier: 'owner@roasttrade.com',
      password: 'owner123',
    );

    expect(find.text('Panel Owner'), findsOneWidget);
    expect(find.text('Pembayaran lunas'), findsOneWidget);
  });

  testWidgets('mengurangi jumlah ke nol meminta konfirmasi sebelum menghapus', (
    WidgetTester tester,
  ) async {
    final service = AuthService();
    final user = await service.register(
      name: 'Test Cart Confirmation',
      email: 'cart-${DateTime.now().microsecondsSinceEpoch}@example.com',
      password: 'rahasia123',
    );
    final database = DatabaseHelper.instance;
    final product = (await database.getAllProducts()).first;
    await database.addToCart(
      user.id,
      (product['id'] as num).toInt(),
      'Whole Bean',
      1,
    );

    final authProvider = AuthProvider();
    await authProvider.restoreSession();
    final cartProvider = CartProvider();
    await cartProvider.loadCart(user.id);
    await tester.pumpWidget(_cartApp(authProvider, cartProvider));

    await tester.tap(find.byIcon(Icons.remove));
    await tester.pumpAndSettle();
    expect(find.text('Hapus produk dari keranjang?'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(cartProvider.items, hasLength(1));

    await tester.tap(find.byIcon(Icons.remove));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(cartProvider.items, isEmpty);
    await database.clearSession();
  });
}
