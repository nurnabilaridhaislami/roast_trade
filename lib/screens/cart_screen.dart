import 'package:flutter/material.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  static const Color espresso = Color(0xFF2B1610);
  static const Color amber = Color(0xFFD98A29);
  static const Color cream = Color(0xFFFAF4EE);

  // Data sementara untuk tampilan keranjang.
  // Nanti akan diganti dengan data dari CartProvider/database.
  final List<Map<String, dynamic>> cartItems = [
    {
      'name': 'Aceh Gayo Arabica',
      'origin': 'Aceh, Indonesia',
      'grind': 'Whole Bean',
      'weight': '250 gram',
      'price': 85000,
      'quantity': 1,
    },
    {
      'name': 'Flores Bajawa',
      'origin': 'Flores, Indonesia',
      'grind': 'Medium',
      'weight': '250 gram',
      'price': 75000,
      'quantity': 2,
    },
  ];

  int get subtotal {
    return cartItems.fold(
      0,
      (total, item) =>
          total + (item['price'] as int) * (item['quantity'] as int),
    );
  }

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

  void updateQuantity(int index, int change) {
    setState(() {
      final newQuantity = (cartItems[index]['quantity'] as int) + change;

      if (newQuantity <= 0) {
        cartItems.removeAt(index);
      } else {
        cartItems[index]['quantity'] = newQuantity;
      }
    });
  }

  void removeItem(int index) {
    setState(() {
      cartItems.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Produk dihapus dari keranjang.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        foregroundColor: espresso,
        elevation: 0,
        title: const Text(
          'Keranjang Saya',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: cartItems.isEmpty
          ? _buildEmptyCart()
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Text(
                        '${cartItems.length} Produk di Keranjang',
                        style: const TextStyle(
                          color: espresso,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      ...List.generate(
                        cartItems.length,
                        (index) => _buildCartItem(index),
                      ),

                      const SizedBox(height: 12),

                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.local_shipping_outlined,
                              color: amber,
                              size: 25,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Pilihan pengiriman akan tersedia saat checkout.',
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                _buildBottomSummary(),
              ],
            ),
    );
  }

  Widget _buildCartItem(int index) {
    final item = cartItems[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDE3D9)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 95,
            height: 115,
            decoration: BoxDecoration(
              color: const Color(0xFFEDE3D9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.coffee, color: espresso, size: 48),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item['name'],
                        style: const TextStyle(
                          color: espresso,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => removeItem(index),
                      constraints: const BoxConstraints(),
                      padding: EdgeInsets.zero,
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
                        size: 21,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 5),

                Text(
                  item['origin'],
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),

                const SizedBox(height: 5),

                Text(
                  '${item['weight']} • ${item['grind']}',
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),

                const SizedBox(height: 10),

                Text(
                  formatRupiah(item['price']),
                  style: const TextStyle(
                    color: amber,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    _quantityButton(
                      icon: Icons.remove,
                      onTap: () => updateQuantity(index, -1),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        '${item['quantity']}',
                        style: const TextStyle(
                          color: espresso,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    _quantityButton(
                      icon: Icons.add,
                      onTap: () => updateQuantity(index, 1),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quantityButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 29,
        height: 29,
        decoration: BoxDecoration(
          color: cream,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 17, color: espresso),
      ),
    );
  }

  Widget _buildBottomSummary() {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEDE3D9))),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Subtotal',
                  style: TextStyle(color: Colors.black54, fontSize: 14),
                ),
                Text(
                  formatRupiah(subtotal),
                  style: const TextStyle(
                    color: espresso,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Ongkos Kirim',
                  style: TextStyle(color: Colors.black54, fontSize: 14),
                ),
                Text(
                  'Dihitung saat checkout',
                  style: TextStyle(
                    color: amber,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const Divider(height: 25),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Sementara',
                  style: TextStyle(
                    color: espresso,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  formatRupiah(subtotal),
                  style: const TextStyle(
                    color: espresso,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              height: 53,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Halaman checkout akan segera dibuat.'),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: espresso,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: const Text(
                  'Lanjut ke Checkout',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.shopping_bag_outlined,
              size: 85,
              color: Color(0xFFB9A99B),
            ),
            const SizedBox(height: 20),
            const Text(
              'Keranjang Masih Kosong',
              style: TextStyle(
                color: espresso,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Yuk, temukan biji kopi favoritmu dan tambahkan ke keranjang.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54, height: 1.5),
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: espresso,
                foregroundColor: Colors.white,
              ),
              child: const Text('Jelajahi Produk'),
            ),
          ],
        ),
      ),
    );
  }
}
