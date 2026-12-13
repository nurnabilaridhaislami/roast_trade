import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../services/database_helper.dart';
import '../utils/report_printer_stub.dart'
    if (dart.library.html) '../utils/report_printer_web.dart' as report_printer;

class SalesReportScreen extends StatefulWidget {
  const SalesReportScreen({super.key});

  @override
  State<SalesReportScreen> createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends State<SalesReportScreen> {
  static const Color espresso = Color(0xFF2B1610);
  static const Color amber = Color(0xFFD98A29);
  static const Color cream = Color(0xFFFAF4EE);

  final _database = DatabaseHelper.instance;
  late DateTimeRange _dateRange;
  List<Map<String, Object?>> _productsSold = [];
  int _orderCount = 0;
  int _paidOrderCount = 0;
  int _unpaidOrderCount = 0;
  int _totalOrderValue = 0;
  int _paidOrderValue = 0;
  int _unpaidOrderValue = 0;
  int _unitsSold = 0;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _dateRange = DateTimeRange(
      start: DateTime(now.year, now.month),
      end: DateTime(now.year, now.month, now.day),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadReport();
    });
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

  String _formatDate(DateTime date) =>
      DateFormat('dd/MM/yyyy').format(date);

  Future<void> _loadReport() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final orders = await _database.getOrdersForReport(
        startDate: _dateRange.start,
        endDate: _dateRange.end,
      );
      final products = await _database.getProductsSoldForReport(
        startDate: _dateRange.start,
        endDate: _dateRange.end,
      );
      final paidOrders = orders
          .where((order) => order['payment_status'] == 'Lunas')
          .toList();
      final unpaidOrders = orders
          .where((order) => order['payment_status'] != 'Lunas')
          .toList();

      if (!mounted) return;
      setState(() {
        _orderCount = orders.length;
        _paidOrderCount = paidOrders.length;
        _unpaidOrderCount = unpaidOrders.length;
        _totalOrderValue = _sumOrderValues(orders);
        _paidOrderValue = _sumOrderValues(paidOrders);
        _unpaidOrderValue = _sumOrderValues(unpaidOrders);
        _productsSold = products;
        _unitsSold = products.fold<int>(
          0,
          (total, product) =>
              total + (product['quantity_sold'] as num).toInt(),
        );
      });
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _errorMessage = error.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  int _sumOrderValues(List<Map<String, Object?>> orders) {
    return orders.fold<int>(
      0,
      (total, order) => total + (order['total_price'] as num).toInt(),
    );
  }

  Future<void> _selectDateRange() async {
    final now = DateTime.now();
    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year, now.month, now.day),
      initialDateRange: _dateRange,
      helpText: 'Pilih periode laporan',
    );
    if (selected == null || !mounted) return;
    setState(() => _dateRange = selected);
    await _loadReport();
  }

  void _printReport() {
    try {
      report_printer.printReport(_buildPrintableReport());
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  String _escapeHtml(String value) {
    return value
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#39;');
  }

  String _buildPrintableReport() {
    final productRows = _productsSold
        .map(
          (product) => '''
            <tr>
              <td>${_escapeHtml(product['product_name'] as String)}</td>
              <td>${(product['quantity_sold'] as num).toInt()}</td>
              <td>${_formatRupiah((product['sales_amount'] as num).toInt())}</td>
            </tr>
          ''',
        )
        .join();
    final bestSeller = _productsSold.isEmpty
        ? 'Belum ada produk terjual pada periode ini.'
        : '${_escapeHtml(_productsSold.first['product_name'] as String)} '
              '(${(_productsSold.first['quantity_sold'] as num).toInt()} unit)';

    return '''
      <!DOCTYPE html>
      <html lang="id">
      <head>
        <meta charset="utf-8">
        <title>Laporan Penjualan RoastTrade</title>
        <style>
          body { font-family: Arial, sans-serif; color: #2B1610; margin: 32px; }
          h1, h2 { margin-bottom: 8px; }
          p { color: #555; }
          table { border-collapse: collapse; width: 100%; margin-top: 16px; }
          th, td { border: 1px solid #ddd; padding: 9px; text-align: left; }
          th { background: #FAF4EE; }
          .summary { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
          .metric { border: 1px solid #ddd; padding: 12px; }
          .metric strong { display: block; margin-top: 6px; font-size: 18px; }
          @media print { body { margin: 12mm; } }
        </style>
      </head>
      <body>
        <h1>Laporan Penjualan RoastTrade</h1>
        <p>Periode ${_formatDate(_dateRange.start)} - ${_formatDate(_dateRange.end)}</p>
        <p>Semua pesanan termasuk yang belum lunas.</p>
        <div class="summary">
          <div class="metric">Total pesanan<strong>$_orderCount</strong></div>
          <div class="metric">Total nilai pesanan<strong>${_formatRupiah(_totalOrderValue)}</strong></div>
          <div class="metric">Sudah lunas ($_paidOrderCount)<strong>${_formatRupiah(_paidOrderValue)}</strong></div>
          <div class="metric">Belum lunas ($_unpaidOrderCount)<strong>${_formatRupiah(_unpaidOrderValue)}</strong></div>
        </div>
        <h2>Produk terlaris</h2>
        <p>$bestSeller</p>
        <h2>Produk terjual</h2>
        <table>
          <thead><tr><th>Produk</th><th>Jumlah</th><th>Penjualan produk</th></tr></thead>
          <tbody>$productRows</tbody>
        </table>
        <script>
          window.onload = function() {
            window.onafterprint = function() { window.close(); };
            window.print();
          };
        </script>
      </body>
      </html>
    ''';
  }

  @override
  Widget build(BuildContext context) {
    final bestSeller = _productsSold.isEmpty ? null : _productsSold.first;
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: espresso,
        foregroundColor: Colors.white,
        title: const Text('Laporan Penjualan'),
        actions: [
          if (kIsWeb)
            IconButton(
              tooltip: 'Cetak laporan',
              onPressed: _isLoading || _errorMessage != null
                  ? null
                  : _printReport,
              icon: const Icon(Icons.print_outlined),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          OutlinedButton.icon(
            onPressed: _isLoading ? null : _selectDateRange,
            icon: const Icon(Icons.date_range),
            label: Text(
              '${_formatDate(_dateRange.start)} - ${_formatDate(_dateRange.end)}',
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ringkasan mencakup semua pesanan, termasuk yang belum lunas. Nilai lunas dan belum lunas dipisahkan.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 16),
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_errorMessage != null)
            Column(
              children: [
                Text(_errorMessage!),
                TextButton(
                  onPressed: _loadReport,
                  child: const Text('Coba lagi'),
                ),
              ],
            )
          else ...[
            _ReportMetric(
              label: 'Total pesanan',
              value: '$_orderCount',
            ),
            _ReportMetric(
              label: 'Total nilai pesanan',
              value: _formatRupiah(_totalOrderValue),
            ),
            _ReportMetric(
              label: 'Sudah lunas ($_paidOrderCount)',
              value: _formatRupiah(_paidOrderValue),
            ),
            _ReportMetric(
              label: 'Belum lunas ($_unpaidOrderCount)',
              value: _formatRupiah(_unpaidOrderValue),
            ),
            _ReportMetric(label: 'Total produk terjual', value: '$_unitsSold'),
            const SizedBox(height: 10),
            Text(
              bestSeller == null
                  ? 'Belum ada produk terjual pada periode ini.'
                  : 'Produk terlaris: ${bestSeller['product_name']} '
                        '(${bestSeller['quantity_sold']} unit)',
              style: const TextStyle(
                color: espresso,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Rincian produk terjual',
              style: TextStyle(
                color: espresso,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            if (_productsSold.isEmpty)
              const Text(
                'Tidak ada produk terjual pada periode ini. Jika sebelumnya ada pesanan, pastikan Customer dan Owner menggunakan URL localhost dengan port yang sama.',
              )
            else
              ..._productsSold.map(
                (product) => Card(
                  color: Colors.white,
                  child: ListTile(
                    title: Text(product['product_name'] as String),
                    subtitle: Text(
                      '${product['quantity_sold']} unit terjual',
                    ),
                    trailing: Text(
                      _formatRupiah(
                        (product['sales_amount'] as num).toInt(),
                      ),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _ReportMetric extends StatelessWidget {
  const _ReportMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: ListTile(
        title: Text(label, style: const TextStyle(color: Colors.black54)),
        subtitle: Text(
          value,
          style: const TextStyle(
            color: Color(0xFF2B1610),
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
