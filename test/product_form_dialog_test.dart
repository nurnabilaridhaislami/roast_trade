import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roast_trade/widgets/product_form_dialog.dart';

void main() {
  testWidgets('harga dengan pemisah ribuan titik disimpan sebagai angka', (
    WidgetTester tester,
  ) async {
    ProductFormResult? submitted;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                submitted = await showDialog<ProductFormResult>(
                  context: context,
                  builder: (_) => const ProductFormDialog(),
                );
              },
              child: const Text('Buka formulir'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka formulir'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(1), 'Kopi Uji');
    await tester.enterText(find.byType(TextFormField).at(2), 'Kapuas');
    await tester.enterText(find.byType(TextFormField).at(5), '120.000');
    await tester.enterText(find.byType(TextFormField).at(6), '10');
    await tester.tap(find.text('Tambah Produk'));
    await tester.pumpAndSettle();

    expect(submitted?.price, 120000);
  });

  testWidgets('harga dengan format pemisah ribuan tidak valid ditolak', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ProductFormDialog()));

    await tester.enterText(find.byType(TextFormField).at(5), '120.00');
    await tester.tap(find.text('Tambah Produk'));
    await tester.pumpAndSettle();

    expect(find.text('Harga > 0'), findsOneWidget);
  });
}
