import 'package:flutter/material.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const Color espresso = Color(0xFF2B1610);
  static const Color amber = Color(0xFFD98A29);
  static const Color cream = Color(0xFFFAF4EE);

  final _addressController = TextEditingController();

  String selectedCourier = 'JNE Regular';
  String selectedPayment = 'Transfer Bank';

  final int subtotal = 235000;
  final int shippingCost = 15000;

  final List<String> couriers = [
    'JNE Regular',
    'J&T Express',
    'SiCepat',
    'Anteraja',
  ];

  final List<String> paymentMethods = [
    'Transfer Bank',
    'COD (Bayar di Tempat)',
    'E-Wallet',
  ];

  int get total => subtotal + shippingCost;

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

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  void processOrder() {
    if (_addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan masukkan alamat pengiriman.')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          icon: const Icon(Icons.check_circle_outline, color: amber, size: 55),
          title: const Text(
            'Pesanan Siap Diproses',
            textAlign: TextAlign.center,
            style: TextStyle(color: espresso, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Tampilan checkout berhasil. Proses penyimpanan pesanan dan pembayaran akan dihubungkan nanti.',
            textAlign: TextAlign.center,
          ),
          actions: [
            Center(
              child: TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text(
                  'Mengerti',
                  style: TextStyle(color: amber, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        );
      },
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
          'Checkout',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ALAMAT PENGIRIMAN
            _sectionTitle(
              icon: Icons.location_on_outlined,
              title: 'Alamat Pengiriman',
            ),

            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: _cardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Nama Penerima',
                    style: TextStyle(
                      color: espresso,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Alamat Lengkap',
                    style: TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _addressController,
                    maxLines: 3,
                    decoration: _inputDecoration(
                      'Masukkan alamat lengkap pengiriman',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // KURIR
            _sectionTitle(
              icon: Icons.local_shipping_outlined,
              title: 'Pilih Pengiriman',
            ),

            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: _cardDecoration(),
              child: Column(
                children: couriers.map((courier) {
                  return RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    activeColor: amber,
                    title: Text(
                      courier,
                      style: const TextStyle(color: espresso, fontSize: 14),
                    ),
                    value: courier,
                    groupValue: selectedCourier,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          selectedCourier = value;
                        });
                      }
                    },
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 24),

            // PEMBAYARAN
            _sectionTitle(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Metode Pembayaran',
            ),

            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: _cardDecoration(),
              child: Column(
                children: paymentMethods.map((method) {
                  return RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    activeColor: amber,
                    title: Text(
                      method,
                      style: const TextStyle(color: espresso, fontSize: 14),
                    ),
                    value: method,
                    groupValue: selectedPayment,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          selectedPayment = value;
                        });
                      }
                    },
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 24),

            // RINGKASAN
            _sectionTitle(
              icon: Icons.receipt_long_outlined,
              title: 'Ringkasan Pembayaran',
            ),

            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: _cardDecoration(),
              child: Column(
                children: [
                  _summaryRow('Subtotal Produk', formatRupiah(subtotal)),
                  const SizedBox(height: 14),
                  _summaryRow('Ongkos Kirim', formatRupiah(shippingCost)),
                  const Divider(height: 28),
                  _summaryRow(
                    'Total Pembayaran',
                    formatRupiah(total),
                    isTotal: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // CATATAN
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF1E2CE),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: espresso, size: 21),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Pastikan alamat dan pilihan pengiriman sudah benar sebelum melanjutkan pesanan.',
                      style: TextStyle(
                        color: espresso,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFEDE3D9))),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 53,
            child: ElevatedButton(
              onPressed: processOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: espresso,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: Text(
                'Buat Pesanan • ${formatRupiah(total)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle({required IconData icon, required String title}) {
    return Row(
      children: [
        Icon(icon, color: amber, size: 23),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: espresso,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(String title, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: isTotal ? espresso : Colors.black54,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            fontSize: isTotal ? 15 : 13,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isTotal ? amber : espresso,
            fontWeight: FontWeight.bold,
            fontSize: isTotal ? 18 : 14,
          ),
        ),
      ],
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: const Color(0xFFEDE3D9)),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
      filled: true,
      fillColor: cream,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE3D6CA)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE3D6CA)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: amber, width: 1.5),
      ),
    );
  }
}
