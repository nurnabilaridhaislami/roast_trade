import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/order_model.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../widgets/product_image.dart';
import '../widgets/status_badges.dart';
import 'cash_payment_screen.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  static const Color espresso = Color(0xFF2B1610);
  static const Color cream = Color(0xFFFAF4EE);
  static const Color amber = Color(0xFFD98A29);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final userId = context.read<AuthProvider>().currentUser?.id;
      if (userId != null) context.read<OrderProvider>().loadOrders(userId);
    });
  }

  String _formatRupiah(int amount) {
    final value = amount.toString();
    final result = StringBuffer();
    for (int i = 0; i < value.length; i++) {
      result.write(value[i]);
      final remaining = value.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) result.write('.');
    }
    return 'Rp$result';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OrderProvider>();
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        foregroundColor: espresso,
        title: const Text(
          'Riwayat Pesanan',
          style: TextStyle(fontWeight: FontWeight.bold, color: espresso),
        ),
        actions: [
          IconButton(
            tooltip: 'Segarkan status pesanan',
            onPressed: () {
              final userId = context.read<AuthProvider>().currentUser?.id;
              if (userId != null) {
                context.read<OrderProvider>().loadOrders(userId);
              }
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: provider.isLoading && provider.orders.isEmpty
          ? const Center(child: CircularProgressIndicator(color: amber))
          : provider.errorMessage != null && provider.orders.isEmpty
          ? Center(child: Text(provider.errorMessage!))
          : provider.orders.isEmpty
          ? const Center(child: Text('Belum ada riwayat pesanan.'))
          : RefreshIndicator(
              onRefresh: () async {
                final userId = context.read<AuthProvider>().currentUser?.id;
                if (userId != null) {
                  await context.read<OrderProvider>().loadOrders(userId);
                }
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: provider.orders.length,
                itemBuilder: (context, index) =>
                    _orderCard(provider.orders[index]),
              ),
            ),
    );
  }

  Widget _orderCard(OrderModel order) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        title: Row(
          children: [
            Expanded(
              child: Text(
                'Pesanan #${order.id}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: espresso,
                ),
              ),
            ),
            OrderStatusBadge(
              status: order.status,
              locked: order.status == 'Selesai',
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            '${order.createdAt.toLocal()}'.split('.').first,
            style: const TextStyle(color: Colors.black54),
          ),
        ),
        children: [
          for (final item in order.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ProductImage(
                    imageUrl: item.imageUrl,
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                    borderRadius: BorderRadius.circular(8),
                    fallbackIconSize: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${item.productName} • ${item.quantity}x • ${item.grindType}',
                      style: const TextStyle(color: espresso),
                    ),
                  ),
                  Text(_formatRupiah(item.subtotal)),
                ],
              ),
            ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Pesanan',
                style: TextStyle(fontWeight: FontWeight.bold, color: espresso),
              ),
              Text(
                _formatRupiah(order.totalAmount),
                style: const TextStyle(
                  color: espresso,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Pembayaran: ${order.paymentStatus}'
              '${order.cashReceived > 0 ? ' • Tunai diterima ${_formatRupiah(order.cashReceived)}' : ''}',
              style: TextStyle(
                color: order.paymentStatus == 'Lunas'
                    ? Colors.green.shade700
                    : Colors.deepOrange,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (order.cashReceived > order.totalAmount)
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Kembalian: ${_formatRupiah(order.cashReceived - order.totalAmount)}',
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 12,
                ),
              ),
            ),
          if (order.paymentStatus == 'Belum Dibayar' && order.id != null) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CashPaymentScreen(
                      orderId: order.id!,
                      totalAmount: order.totalAmount,
                    ),
                  ),
                ),
                icon: const Icon(Icons.payments_outlined),
                label: const Text('Bayar tunai'),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Kurir: ${order.shippingCourier ?? '-'}  •  Pembayaran: ${order.paymentMethod ?? '-'}',
              style: const TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
