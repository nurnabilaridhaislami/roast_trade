import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product_model.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../widgets/product_image.dart';
import '../widgets/status_badges.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductModel product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  static const Color espresso = Color(0xFF2B1610);
  static const Color amber = Color(0xFFD98A29);
  static const Color cream = Color(0xFFFAF4EE);

  String selectedGrind = 'Whole Bean';
  int quantity = 1;

  String formatRupiah(int price) {
    final value = price.toString();
    final result = StringBuffer();

    for (int i = 0; i < value.length; i++) {
      result.write(value[i]);

      final remaining = value.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) {
        result.write('.');
      }
    }

    return 'Rp$result';
  }

  Future<void> addToCart() async {
    if (widget.product.stock <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maaf, produk sedang habis.')),
      );
      return;
    }

    try {
      await context.read<CartProvider>().addToCart(
        widget.product,
        grindType: selectedGrind,
        quantity: quantity,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${widget.product.name} ditambahkan ke keranjang.'),
        backgroundColor: espresso,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    final product = provider.allProducts
            .where((item) => item.id == widget.product.id)
            .firstOrNull ??
        widget.product;
    final user = context.watch<AuthProvider>().currentUser;
    final isFavorite =
        user != null &&
        product.id != null &&
        provider.isFavorite(product.id!);

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        foregroundColor: espresso,
        elevation: 0,
        title: const Text(
          'Detail Produk',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Hapus dari favorit' : 'Tambah ke favorit',
            onPressed: user == null || product.id == null
                ? null
                : () async {
                    try {
                      await context.read<ProductProvider>().toggleFavorite(
                        user.id,
                        product.id!,
                      );
                    } catch (error) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            error.toString().replaceFirst('Exception: ', ''),
                          ),
                        ),
                      );
                    }
                  },
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : espresso,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // GAMBAR PRODUK
            Container(
              width: double.infinity,
              height: 290,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xFFEDE3D9),
                borderRadius: BorderRadius.circular(22),
              ),
              child: ProductImage(
                imageUrl: product.imageUrl,
                width: double.infinity,
                height: 290,
                fit: BoxFit.cover,
                borderRadius: BorderRadius.circular(22),
                fallbackIconSize: 100,
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // KATEGORI & STATUS STOK
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1E2CE),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          product.category,
                          style: const TextStyle(
                            color: espresso,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      if (product.stock <= 0)
                        StockStatusBadge(stock: product.stock, isStaff: false),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // NAMA PRODUK
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: espresso,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // HARGA
                  if (product.discountPercent > 0)
                    Text(
                      formatRupiah(product.price),
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black45,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  Text(
                    formatRupiah(product.discountedPrice),
                    style: const TextStyle(
                      fontSize: 22,
                      color: amber,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // INFORMASI PRODUK
                  const Text(
                    'Informasi Produk',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: espresso,
                    ),
                  ),

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: _infoCard(
                          Icons.location_on_outlined,
                          'Asal Kopi',
                          product.origin,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _infoCard(
                          Icons.local_fire_department_outlined,
                          'Roast Level',
                          product.roastLevel,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _infoCard(
                          Icons.scale_outlined,
                          'Berat',
                          '${product.weightGram} gram',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _infoCard(
                          Icons.inventory_2_outlined,
                          'Stok',
                          product.stock <= 0
                              ? 'Stok Habis'
                              : '${product.stock} tersedia',
                          valueColor: product.stock <= 0 ? Colors.red.shade700 : null,
                          highlightRed: product.stock <= 0,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // DESKRIPSI
                  const Text(
                    'Deskripsi dan Catatan Rasa',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: espresso,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    product.description.isNotEmpty
                        ? product.description
                        : 'Informasi rasa produk belum tersedia.',
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.7,
                      color: Colors.black54,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // PILIHAN GRIND
                  const Text(
                    'Pilih Jenis Gilingan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: espresso,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 9,
                    runSpacing: 9,
                    children: ['Whole Bean', 'Fine', 'Medium', 'Coarse'].map((
                      grind,
                    ) {
                      final isSelected = selectedGrind == grind;

                      return ChoiceChip(
                        label: Text(grind),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            selectedGrind = grind;
                          });
                        },
                        selectedColor: espresso,
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : espresso,
                          fontWeight: FontWeight.w600,
                        ),
                        side: const BorderSide(color: Color(0xFFE3D6CA)),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),

                  // JUMLAH PRODUK
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Jumlah',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: espresso,
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE3D6CA)),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: quantity > 1
                                  ? () {
                                      setState(() => quantity--);
                                    }
                                  : null,
                              icon: const Icon(Icons.remove),
                              color: espresso,
                            ),
                            Text(
                              '$quantity',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            IconButton(
                              onPressed: quantity < product.stock
                                  ? () {
                                      setState(() => quantity++);
                                    }
                                  : null,
                              icon: const Icon(Icons.add),
                              color: espresso,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),
                ],
              ),
            ),
          ],
        ),
      ),

      // TOMBOL TAMBAH KERANJANG
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFEDE3D9))),
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Harga',
                      style: TextStyle(color: Colors.black54, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatRupiah(product.discountedPrice * quantity),
                      style: const TextStyle(
                        color: espresso,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: product.stock > 0 ? addToCart : null,
                    icon: const Icon(Icons.shopping_cart_outlined),
                    label: Text(
                      product.stock > 0 ? 'Tambah' : 'Stok Habis',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: espresso,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoCard(
    IconData icon,
    String title,
    String value, {
    Color? valueColor,
    bool highlightRed = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: highlightRed ? Colors.red.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlightRed ? Colors.red.shade300 : const Color(0xFFEDE3D9),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: highlightRed ? Colors.red.shade700 : amber,
            size: 22,
          ),
          const SizedBox(height: 9),
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: valueColor ?? espresso,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
