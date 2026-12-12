import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:roast_trade/providers/auth_provider.dart';
import 'package:roast_trade/providers/cart_provider.dart';
import 'package:roast_trade/providers/order_provider.dart';
import 'package:roast_trade/providers/product_provider.dart';
import 'package:roast_trade/screens/login_screen.dart';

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

Future<void> _enterCredentials(
  WidgetTester tester, {
  required String identifier,
  required String password,
}) async {
  await tester.enterText(find.byType(TextField).at(0), identifier);
  await tester.enterText(find.byType(TextField).at(1), password);
  await tester.ensureVisible(find.text('Masuk'));
  await tester.tap(find.text('Masuk'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 450));
}

void main() {
  testWidgets('login dengan email membuka dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_loginApp());

    await _enterCredentials(
      tester,
      identifier: 'nabila@roasttrade.com',
      password: '123456',
    );
    await tester.pumpAndSettle();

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
    await tester.pumpAndSettle();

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
}
