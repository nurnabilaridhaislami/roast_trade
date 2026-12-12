import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const Color _espresso = Color(0xFF2B1610);
  static const Color _amber = Color(0xFFD98A29);
  static const Color _cream = Color(0xFFFAF4EE);

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: _espresso,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
    Color? iconColor,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: _cream,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor ?? _espresso, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: _espresso,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10, top: 22),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: _espresso,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      appBar: AppBar(
        backgroundColor: _espresso,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Profil Saya',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Kartu profil pengguna
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_espresso, Color(0xFF543126)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Container(
                    width: 85,
                    height: 85,
                    decoration: BoxDecoration(
                      color: _cream,
                      shape: BoxShape.circle,
                      border: Border.all(color: _amber, width: 3),
                    ),
                    child: const Icon(Icons.person, size: 48, color: _espresso),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Pengguna RoastTrade',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'user@roasttrade.com',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 18),
                  OutlinedButton(
                    onPressed: () {
                      _showMessage(
                        context,
                        'Fitur edit profil akan segera tersedia.',
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: _amber),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Edit Profil'),
                  ),
                ],
              ),
            ),

            // Menu akun
            _buildSectionTitle('Akun Saya'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _buildMenuItem(
                    context: context,
                    icon: Icons.person_outline,
                    title: 'Informasi Pribadi',
                    subtitle: 'Atur nama, email, dan nomor telepon',
                    onTap: () {
                      _showMessage(
                        context,
                        'Halaman informasi pribadi akan segera tersedia.',
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 70),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.location_on_outlined,
                    title: 'Alamat Pengiriman',
                    subtitle: 'Kelola alamat pengiriman',
                    onTap: () {
                      _showMessage(
                        context,
                        'Fitur alamat pengiriman akan segera tersedia.',
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 70),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.shopping_bag_outlined,
                    title: 'Pesanan Saya',
                    subtitle: 'Lihat riwayat pesanan',
                    onTap: () {
                      _showMessage(
                        context,
                        'Halaman riwayat pesanan akan segera dihubungkan.',
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 70),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.favorite_border,
                    title: 'Produk Favorit',
                    subtitle: 'Produk yang kamu sukai',
                    onTap: () {
                      _showMessage(
                        context,
                        'Fitur produk favorit akan segera tersedia.',
                      );
                    },
                  ),
                ],
              ),
            ),

            // Menu lainnya
            _buildSectionTitle('Lainnya'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _buildMenuItem(
                    context: context,
                    icon: Icons.info_outline,
                    title: 'Tentang RoastTrade',
                    subtitle: 'Informasi aplikasi',
                    onTap: () {
                      _showMessage(
                        context,
                        'RoastTrade - Specialty Coffee Trade.',
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 70),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.help_outline,
                    title: 'Bantuan',
                    subtitle: 'Pusat bantuan pengguna',
                    onTap: () {
                      _showMessage(
                        context,
                        'Pusat bantuan akan segera tersedia.',
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Tombol keluar
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (dialogContext) {
                      return AlertDialog(
                        title: const Text('Keluar Akun'),
                        content: const Text(
                          'Apakah kamu yakin ingin keluar dari akun?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(dialogContext);
                            },
                            child: const Text('Batal'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(dialogContext);
                              _showMessage(
                                context,
                                'Fitur keluar akan dihubungkan ke sistem akun.',
                              );
                            },
                            child: const Text(
                              'Keluar',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text(
                  'Keluar',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Center(
              child: Text(
                'RoastTrade v1.0.0',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
