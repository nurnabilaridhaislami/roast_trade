import 'package:flutter/material.dart';

class OrderStatusStyle {
  const OrderStatusStyle({
    required this.backgroundColor,
    required this.borderColor,
    required this.textColor,
  });

  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;

  static OrderStatusStyle of(String status) {
    switch (status) {
      case 'Selesai':
        return OrderStatusStyle(
          backgroundColor: Colors.green.shade50,
          borderColor: Colors.green.shade400,
          textColor: Colors.green.shade800,
        );
      case 'Dikirim':
        return OrderStatusStyle(
          backgroundColor: Colors.blue.shade50,
          borderColor: Colors.blue.shade400,
          textColor: Colors.blue.shade800,
        );
      case 'Diproses':
      default:
        return OrderStatusStyle(
          backgroundColor: Colors.yellow.shade100,
          borderColor: Colors.amber.shade700,
          textColor: const Color(0xFF7A5900),
        );
    }
  }
}

class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({
    super.key,
    required this.status,
    this.locked = false,
  });

  final String status;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final style = OrderStatusStyle.of(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: style.backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: style.borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (locked) ...[
            Icon(Icons.lock_outline, size: 13, color: style.textColor),
            const SizedBox(width: 4),
          ],
          Text(
            status,
            style: TextStyle(
              color: style.textColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class StockStatusBadge extends StatelessWidget {
  const StockStatusBadge({
    super.key,
    required this.stock,
    required this.isStaff,
  });

  static const int lowStockLimit = 5;

  final int stock;
  final bool isStaff;

  @override
  Widget build(BuildContext context) {
    if (stock <= 0) {
      return _pill(
        label: 'Stok Habis',
        backgroundColor: Colors.red.shade50,
        borderColor: Colors.red.shade400,
        textColor: Colors.red.shade800,
      );
    }
    if (isStaff && stock <= lowStockLimit) {
      return _pill(
        label: 'Stok Limit ($stock)',
        backgroundColor: Colors.yellow.shade100,
        borderColor: Colors.amber.shade700,
        textColor: const Color(0xFF7A5900),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _pill({
    required String label,
    required Color backgroundColor,
    required Color borderColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
