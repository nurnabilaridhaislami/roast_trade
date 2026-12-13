import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import 'order_history_screen.dart';

class CashPaymentScreen extends StatefulWidget {
  const CashPaymentScreen({
    super.key,
    required this.orderId,
    required this.totalAmount,
  });

  final int orderId;
  final int totalAmount;

  @override
  State<CashPaymentScreen> createState() => _CashPaymentScreenState();
}

class _CashPaymentScreenState extends State<CashPaymentScreen> {
  static const Color espresso = Color(0xFF2B1610);
  static const Color amber = Color(0xFFD98A29);
  static const Color cream = Color(0xFFFAF4EE);

  final _cashController = TextEditingController();
  bool _isSubmitting = false;

  int get _cashReceived => int.tryParse(_cashController.text) ?? 0;
  int get _change => _cashReceived >= widget.totalAmount
      ? _cashReceived - widget.totalAmount
      : 0;
  int get _shortfall => widget.totalAmount > _cashReceived
      ? widget.totalAmount - _cashReceived
      : 0;

  @override
  void dispose() {
    _cashController.dispose();
    super.dispose();
  }

  String _formatRupiah(int amount) {
    final value = amount.toString();
    final result = StringBuffer();
    for (var index = 0; index < value.length; index++) {
      result.write(value[index]);
      final remaining = value.length - index - 1;
      if (remaining > 0 && remaining % 3 == 0) result.write('.');
    }
    return 'Rp$result';
  }

  Future<void> _confirmPayment() async {
    if (_isSubmitting) return;
    if (_cashReceived < widget.totalAmount) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Uang masih kurang ${_formatRupiah(_shortfall)}.'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final userId = context.read<AuthProvider>().currentUser?.id;
      final change = await context.read<OrderProvider>().submitCashPayment(
        orderId: widget.orderId,
        cashReceived: _cashReceived,
        userId: userId,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Pembayaran Dikirim'),
          content: Text(
            'Nominal tunai pesanan #${widget.orderId} menunggu verifikasi Admin.'
            '\nKembalian: ${_formatRupiah(change)}',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Lihat Pesanan'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => const OrderHistoryScreen(),
        ),
        (route) => route.isFirst,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _viewOrders() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const OrderHistoryScreen()),
      (route) => route.isFirst,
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
        title: const Text('Pembayaran Tunai'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pesanan #${widget.orderId}',
                    style: const TextStyle(
                      color: espresso,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text('Total yang harus dibayar'),
                  const SizedBox(height: 6),
                  Text(
                    _formatRupiah(widget.totalAmount),
                    style: const TextStyle(
                      color: amber,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 22),
                  TextField(
                    controller: _cashController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Uang tunai yang diterima',
                      prefixText: 'Rp ',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_cashReceived >= widget.totalAmount)
                    _PaymentAmountRow(
                      label: 'Kembalian',
                      amount: _formatRupiah(_change),
                      color: Colors.green.shade700,
                    )
                  else if (_cashReceived > 0)
                    _PaymentAmountRow(
                      label: 'Kekurangan',
                      amount: _formatRupiah(_shortfall),
                      color: Colors.red.shade700,
                    ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _confirmPayment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: espresso,
                        foregroundColor: Colors.white,
                      ),
                      child: _isSubmitting
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Kirim untuk Verifikasi'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          TextButton(
            onPressed: _viewOrders,
            child: const Text('Bayar nanti, lihat riwayat pesanan'),
          ),
        ],
      ),
    );
  }
}

class _PaymentAmountRow extends StatelessWidget {
  const _PaymentAmountRow({
    required this.label,
    required this.amount,
    required this.color,
  });

  final String label;
  final String amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: color)),
        Text(
          amount,
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
