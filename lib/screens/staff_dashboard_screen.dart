import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/order_model.dart';
import '../models/product_model.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../providers/product_provider.dart';
import '../widgets/product_form_dialog.dart';
import '../widgets/product_image.dart';
import '../widgets/roast_trade_logo.dart';
import '../widgets/status_badges.dart';
import 'sales_report_screen.dart';
import 'splash_screen.dart';

class StaffDashboardScreen extends StatefulWidget {
  const StaffDashboardScreen({super.key});

  @override
  State<StaffDashboardScreen> createState() => _StaffDashboardScreenState();
}

class _StaffDashboardScreenState extends State<StaffDashboardScreen> {
  static const Color espresso = Color(0xFF2B1610);
  static const Color amber = Color(0xFFD98A29);
  static const Color cream = Color(0xFFFAF4EE);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refresh();
    });
  }

  Future<void> _refresh() async {
    await Future.wait([
      context.read<ProductProvider>().loadProducts(),
      context.read<OrderProvider>().loadAllOrders(),
    ]);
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

  Future<void> _editDiscount(ProductModel product) async {
    final discount = await showDialog<int>(
      context: context,
      builder: (_) => _ProductDiscountDialog(
        productName: product.name,
        initialDiscount: product.discountPercent,
      ),
    );
    if (discount == null || !mounted) return;

    final productId = product.id;
    if (productId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ID produk tidak valid.')),
      );
      return;
    }

    try {
      await context.read<ProductProvider>().updateDiscount(
        productId,
        discount,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Diskon produk berhasil diperbarui.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Future<void> _editProductNumber(
    ProductModel product, {
    required String title,
    required String label,
    required int initialValue,
    required int minimum,
    required String validationMessage,
    String? prefixText,
    String? suffixText,
    required Future<void> Function(int productId, int value) save,
    required String successMessage,
  }) async {
    final value = await showDialog<int>(
      context: context,
      builder: (_) => _ProductNumberDialog(
        title: title,
        label: label,
        initialValue: initialValue,
        minimum: minimum,
        validationMessage: validationMessage,
        prefixText: prefixText,
        suffixText: suffixText,
      ),
    );
    if (value == null || !mounted) return;
    final productId = product.id;
    if (productId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ID produk tidak valid.')),
      );
      return;
    }

    try {
      await save(productId, value);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(successMessage)),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Future<void> _editPrice(ProductModel product) => _editProductNumber(
    product,
    title: 'Ubah Harga Jual',
    label: 'Harga jual',
    initialValue: product.price,
    minimum: 1,
    validationMessage: 'Harga jual harus lebih dari Rp0.',
    prefixText: 'Rp ',
    save: (productId, value) =>
        context.read<ProductProvider>().updatePrice(productId, value),
    successMessage: 'Harga jual berhasil diperbarui.',
  );

  Future<void> _editStock(ProductModel product) => _editProductNumber(
    product,
    title: 'Ubah Stok',
    label: 'Jumlah stok',
    initialValue: product.stock,
    minimum: 0,
    validationMessage: 'Stok tidak boleh kurang dari nol.',
    suffixText: 'unit',
    save: (productId, value) =>
        context.read<ProductProvider>().updateStock(productId, value),
    successMessage: 'Stok produk berhasil diperbarui.',
  );

  Future<void> _addProduct() async {
    final result = await showDialog<ProductFormResult>(
      context: context,
      builder: (_) => const ProductFormDialog(),
    );
    if (result == null || !mounted) return;
    try {
      await context.read<ProductProvider>().createProduct(
        name: result.name,
        category: result.category,
        origin: result.origin,
        process: result.process,
        roastLevel: result.roastLevel,
        tastingNotes: result.tastingNotes,
        weightGram: result.weightGram,
        price: result.price,
        stock: result.stock,
        imageUrl: result.imageUrl,
        discountPercent: result.discountPercent,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produk baru berhasil ditambahkan.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Future<void> _editFullProduct(ProductModel product) async {
    final productId = product.id;
    if (productId == null) return;
    final result = await showDialog<ProductFormResult>(
      context: context,
      builder: (_) => ProductFormDialog(product: product),
    );
    if (result == null || !mounted) return;
    try {
      await context.read<ProductProvider>().updateProduct(
        productId: productId,
        name: result.name,
        category: result.category,
        origin: result.origin,
        process: result.process,
        roastLevel: result.roastLevel,
        tastingNotes: result.tastingNotes,
        weightGram: result.weightGram,
        price: result.price,
        stock: result.stock,
        imageUrl: result.imageUrl,
        discountPercent: result.discountPercent,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Detail produk berhasil diperbarui.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Future<void> _deleteProduct(ProductModel product) async {
    final productId = product.id;
    if (productId == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text(
          'Apakah Anda yakin ingin menghapus "${product.name}"? Produk akan dihapus dari katalog.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await context.read<ProductProvider>().deleteProduct(productId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${product.name} berhasil dihapus.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Future<void> _changeOrderStatus(OrderModel order, String status) async {
    if (order.status == 'Selesai') return;
    if (status == 'Selesai') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Konfirmasi Selesaikan Pesanan'),
          content: Text(
            'Pesanan #${order.id} akan diubah ke status Selesai. '
            'Status pesanan tidak dapat diubah lagi setelah selesai. Lanjutkan?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.green.shade700,
                foregroundColor: Colors.white,
              ),
              child: const Text('Ya, Selesaikan'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }

    try {
      await context.read<OrderProvider>().updateOrderStatus(order.id!, status);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status pesanan #${order.id} diubah ke $status.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Future<void> _verifyPayment(OrderModel order) async {
    try {
      await context.read<OrderProvider>().verifyCashPayment(order.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pembayaran berhasil diverifikasi.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Future<void> _logout() async {
    try {
      await context.read<AuthProvider>().logout();
      if (!mounted) return;
      context.read<CartProvider>().resetForLogout();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const SplashScreen()),
        (_) => false,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final products = context.watch<ProductProvider>();
    final orders = context.watch<OrderProvider>();
    if (user == null) return const SizedBox.shrink();

    final paidOrders = orders.orders
        .where((order) => order.paymentStatus == 'Lunas')
        .toList();
    final unpaidOrders = orders.orders
        .where((order) => order.paymentStatus != 'Lunas')
        .length;
    final totalPaid = paidOrders.fold<int>(
      0,
      (total, order) => total + order.totalAmount,
    );

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: espresso,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            const RoastTradeLogo(size: 30),
            const SizedBox(width: 10),
            Text(user.isOwner ? 'Panel Owner' : 'Panel Admin'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Segarkan data',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Keluar',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Text(
              'Halo, ${user.name}',
              style: const TextStyle(
                color: espresso,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(user.isOwner ? 'Pemilik • akses penuh' : 'Admin • operasional'),
            if (user.isOwner) ...[
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      label: 'Total pesanan',
                      value: '${orders.orders.length}',
                      icon: Icons.receipt_long,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SummaryCard(
                      label: 'Belum lunas',
                      value: '$unpaidOrders',
                      icon: Icons.pending_actions,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _SummaryCard(
                label: 'Pembayaran lunas',
                value: _formatRupiah(totalPaid),
                icon: Icons.payments,
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SalesReportScreen(),
                  ),
                ),
                icon: const Icon(Icons.print_outlined),
                label: const Text('Laporan Penjualan'),
                style: FilledButton.styleFrom(
                  backgroundColor: espresso,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: _sectionTitle('Kelola produk')),
                FilledButton.icon(
                  onPressed: _addProduct,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah Produk'),
                  style: FilledButton.styleFrom(
                    backgroundColor: amber,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (products.isLoading && products.allProducts.isEmpty)
              const Center(child: CircularProgressIndicator())
            else if (products.errorMessage != null)
              Text(products.errorMessage!)
            else if (products.allProducts.isEmpty)
              const Text('Belum ada produk.')
            else
              ...products.allProducts.map((product) {
                final isOutOfStock = product.stock <= 0;
                final isLowStock =
                    product.stock > 0 &&
                    product.stock <= StockStatusBadge.lowStockLimit;
                return Card(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: isOutOfStock
                          ? Colors.red.shade300
                          : isLowStock
                          ? Colors.amber.shade600
                          : Colors.transparent,
                      width: (isOutOfStock || isLowStock) ? 1.2 : 0,
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    leading: ProductImage(
                      imageUrl: product.imageUrl,
                      width: 54,
                      height: 54,
                      fit: BoxFit.cover,
                      borderRadius: BorderRadius.circular(10),
                      fallbackIconSize: 26,
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            product.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (isOutOfStock || isLowStock)
                          StockStatusBadge(
                            stock: product.stock,
                            isStaff: true,
                          ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 3),
                        Text(
                          'Harga ${_formatRupiah(product.price)} • '
                          'Stok ${product.stock} • '
                          'Harga promo ${_formatRupiah(product.discountedPrice)}',
                        ),
                        if (isOutOfStock)
                          Text(
                            'Stok habis, segera sediakan kembali.',
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        else if (isLowStock)
                          const Text(
                            'Stok limit, segera sediakan kembali.',
                            style: TextStyle(
                              color: Color(0xFF7A5900),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                    trailing: IconButton(
                      tooltip: 'Kelola produk',
                      onPressed: product.id == null
                          ? null
                          : () => _showProductActions(product),
                      icon: const Icon(Icons.edit_outlined, color: amber),
                    ),
                  ),
                );
              }),
            const SizedBox(height: 20),
            _sectionTitle('Kelola pesanan'),
            if (orders.isLoading && orders.orders.isEmpty)
              const Center(child: CircularProgressIndicator())
            else if (orders.errorMessage != null)
              Text(orders.errorMessage!)
            else if (orders.orders.isEmpty)
              const Text(
                'Belum ada pesanan di database ini. Untuk Chrome, pastikan Customer dan staf membuka URL localhost dengan port yang sama.',
              )
            else
              ...orders.orders.map(_orderCard),
          ],
        ),
      ),
    );
  }

  Future<void> _showProductActions(ProductModel product) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.edit_note_outlined),
              title: const Text('Edit detail produk'),
              onTap: () => Navigator.pop(sheetContext, 'edit'),
            ),
            ListTile(
              leading: const Icon(Icons.sell_outlined),
              title: const Text('Atur harga jual'),
              onTap: () => Navigator.pop(sheetContext, 'price'),
            ),
            ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: const Text('Atur stok'),
              onTap: () => Navigator.pop(sheetContext, 'stock'),
            ),
            ListTile(
              leading: const Icon(Icons.percent),
              title: const Text('Atur diskon'),
              onTap: () => Navigator.pop(sheetContext, 'discount'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text(
                'Hapus produk',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () => Navigator.pop(sheetContext, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (action == 'edit') {
      await _editFullProduct(product);
    } else if (action == 'price') {
      await _editPrice(product);
    } else if (action == 'stock') {
      await _editStock(product);
    } else if (action == 'discount') {
      await _editDiscount(product);
    } else if (action == 'delete') {
      await _deleteProduct(product);
    }
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          color: espresso,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _orderCard(OrderModel order) {
    final statusStyle = OrderStatusStyle.of(order.status);
    final isCompleted = order.status == 'Selesai';
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: statusStyle.borderColor.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Pesanan #${order.id} • ${order.customerName ?? 'Customer'}',
                    style: const TextStyle(
                      color: espresso,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                OrderStatusBadge(status: order.status, locked: isCompleted),
              ],
            ),
            const SizedBox(height: 6),
            Text('Total: ${_formatRupiah(order.totalAmount)}'),
            Text('Pembayaran: ${order.paymentStatus} • ${order.paymentMethod}'),
            if (order.cashReceived > 0)
              Text('Uang tunai diterima: ${_formatRupiah(order.cashReceived)}'),
            if (order.paymentStatus == 'Menunggu Verifikasi')
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: order.id == null
                      ? null
                      : () => _verifyPayment(order),
                  icon: const Icon(Icons.verified_outlined),
                  label: const Text('Verifikasi pembayaran'),
                ),
              ),
            const SizedBox(height: 10),
            if (isCompleted)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: statusStyle.backgroundColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: statusStyle.borderColor),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lock_outline,
                      size: 18,
                      color: statusStyle.textColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Status pesanan Selesai (dikunci dan tidak dapat diubah lagi)',
                        style: TextStyle(
                          color: statusStyle.textColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Status pesanan',
                  isDense: true,
                  filled: true,
                  fillColor: statusStyle.backgroundColor,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: statusStyle.borderColor),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: statusStyle.borderColor),
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: order.status,
                    isExpanded: true,
                    isDense: true,
                    items: ['Diproses', 'Dikirim', 'Selesai'].map((status) {
                      final itemStyle = OrderStatusStyle.of(status);
                      return DropdownMenuItem<String>(
                        value: status,
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: itemStyle.borderColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              status,
                              style: TextStyle(
                                color: itemStyle.textColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: order.id == null
                        ? null
                        : (status) {
                            if (status != null && status != order.status) {
                              _changeOrderStatus(order, status);
                            }
                          },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProductDiscountDialog extends StatefulWidget {
  const _ProductDiscountDialog({
    required this.productName,
    required this.initialDiscount,
  });

  final String productName;
  final int initialDiscount;

  @override
  State<_ProductDiscountDialog> createState() => _ProductDiscountDialogState();
}

class _ProductDiscountDialogState extends State<_ProductDiscountDialog> {
  late final TextEditingController _controller;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialDiscount.toString(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final discount = int.tryParse(_controller.text);
    if (discount == null || discount < 0 || discount > 100) {
      setState(() => _errorMessage = 'Masukkan angka dari 0 sampai 100.');
      return;
    }
    Navigator.of(context).pop(discount);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Diskon ${widget.productName}'),
      content: TextField(
        controller: _controller,
        keyboardType: TextInputType.number,
        onChanged: (_) {
          if (_errorMessage != null) {
            setState(() => _errorMessage = null);
          }
        },
        decoration: InputDecoration(
          labelText: 'Diskon',
          suffixText: '%',
          helperText: 'Masukkan angka 0 sampai 100.',
          errorText: _errorMessage,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _save, child: const Text('Simpan')),
      ],
    );
  }
}

class _ProductNumberDialog extends StatefulWidget {
  const _ProductNumberDialog({
    required this.title,
    required this.label,
    required this.initialValue,
    required this.minimum,
    required this.validationMessage,
    this.prefixText,
    this.suffixText,
  });

  final String title;
  final String label;
  final int initialValue;
  final int minimum;
  final String validationMessage;
  final String? prefixText;
  final String? suffixText;

  @override
  State<_ProductNumberDialog> createState() => _ProductNumberDialogState();
}

class _ProductNumberDialogState extends State<_ProductNumberDialog> {
  late final TextEditingController _controller;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.initialValue}');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final value = int.tryParse(_controller.text);
    if (value == null || value < widget.minimum) {
      setState(() => _errorMessage = widget.validationMessage);
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        keyboardType: TextInputType.number,
        onChanged: (_) {
          if (_errorMessage != null) {
            setState(() => _errorMessage = null);
          }
        },
        decoration: InputDecoration(
          labelText: widget.label,
          prefixText: widget.prefixText,
          suffixText: widget.suffixText,
          errorText: _errorMessage,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _save, child: const Text('Simpan')),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xFFD98A29)),
            const SizedBox(height: 10),
            Text(label, style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: Color(0xFF2B1610),
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
