import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../providers/product_provider.dart';
import 'cash_payment_screen.dart';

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
  final Map<String, int> _shippingPrices = const {
    'JNE Regular': 15000,
    'J&T Express': 18000,
    'SiCepat': 16000,
    'Anteraja': 17000,
  };
  String _selectedCourier = 'JNE Regular';
  bool _isSubmitting = false;

  int get _shippingCost => _shippingPrices[_selectedCourier]!;

  @override
  void initState() {
    super.initState();
    _addressController.text =
        context.read<AuthProvider>().currentUser?.address ?? '';
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  String _formatRupiah(int price) {
    final value = price.toString();
    final result = StringBuffer();
    for (int i = 0; i < value.length; i++) {
      result.write(value[i]);
      final remaining = value.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) result.write('.');
    }
    return 'Rp$result';
  }

  Future<void> _submitOrder() async {
    if (_isSubmitting) return;
    final totalAmount =
        context.read<CartProvider>().totalPrice + _shippingCost;
    final address = _addressController.text.trim();
    if (address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan masukkan alamat pengiriman.')),
      );
      return;
    }
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan masuk untuk membuat pesanan.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final orderId = await context.read<OrderProvider>().createOrder(
        userId: user.id,
        shippingAddress: address,
        shippingCourier: _selectedCourier,
        paymentMethod: 'Tunai',
        shippingCost: _shippingCost,
      );
      await context.read<CartProvider>().loadCart(user.id);
      await context.read<ProductProvider>().loadProducts();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => CashPaymentScreen(
            orderId: orderId,
            totalAmount: totalAmount,
          ),
        ),
        (route) => route.isFirst,
      );
    } catch (error) {
      if (!mounted) return;
      final message =
          context.read<OrderProvider>().errorMessage ??
          error.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final subtotal = cart.totalPrice;
    final total = subtotal + _shippingCost;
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
      body: cart.items.isEmpty
          ? const Center(child: Text('Keranjang masih kosong.'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(
                    icon: Icons.location_on_outlined,
                    title: 'Alamat Pengiriman',
                  ),
                  const SizedBox(height: 14),
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.watch<AuthProvider>().currentUser?.name ??
                              'Penerima',
                          style: const TextStyle(
                            color: espresso,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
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
                  _sectionTitle(
                    icon: Icons.local_shipping_outlined,
                    title: 'Pilih Pengiriman',
                  ),
                  const SizedBox(height: 14),
                  _card(
                    child: Column(
                      children: _shippingPrices.entries
                          .map(
                            (entry) => RadioListTile<String>(
                              contentPadding: EdgeInsets.zero,
                              activeColor: amber,
                              title: Text(entry.key),
                              subtitle: Text(_formatRupiah(entry.value)),
                              value: entry.key,
                              groupValue: _selectedCourier,
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _selectedCourier = value);
                                }
                              },
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _sectionTitle(
                    icon: Icons.account_balance_wallet_outlined,
                    title: 'Metode Pembayaran',
                  ),
                  const SizedBox(height: 14),
                  _card(
                    child: const ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.payments_outlined, color: amber),
                      title: Text('Tunai'),
                      subtitle: Text(
                        'Masukkan nominal uang yang dibayarkan setelah membuat pesanan.',
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _sectionTitle(
                    icon: Icons.receipt_long_outlined,
                    title: 'Ringkasan Pembayaran',
                  ),
                  const SizedBox(height: 14),
                  _card(
                    child: Column(
                      children: [
                        _summaryRow('Subtotal Produk', subtotal),
                        const SizedBox(height: 14),
                        _summaryRow('Ongkos Kirim', _shippingCost),
                        const Divider(height: 28),
                        _summaryRow(
                          'Total Pembayaran',
                          total,
                          isTotal: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: cart.items.isEmpty
          ? null
          : Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFEDE3D9))),
              ),
              child: SafeArea(
                child: SizedBox(
                  height: 53,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitOrder,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: espresso,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Buat Pesanan • ${_formatRupiah(total)}',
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

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFEDE3D9)),
      ),
      child: child,
    );
  }

  Widget _summaryRow(String label, int amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isTotal ? espresso : Colors.black54,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            fontSize: isTotal ? 15 : 13,
          ),
        ),
        Text(
          _formatRupiah(amount),
          style: TextStyle(
            color: isTotal ? amber : espresso,
            fontWeight: FontWeight.bold,
            fontSize: isTotal ? 18 : 14,
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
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
