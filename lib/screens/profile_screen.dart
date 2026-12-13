import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/roast_trade_logo.dart';
import 'favorite_screen.dart';
import 'order_history_screen.dart';
import 'splash_screen.dart';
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

  Future<void> _editProfile(BuildContext context, UserModel user) async {
    final nameController = TextEditingController(text: user.name);
    final emailController = TextEditingController(text: user.email);
    final phoneController = TextEditingController(text: user.phone);
    final addressController = TextEditingController(text: user.address);
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Profil'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _profileField(nameController, 'Nama'),
                _profileField(emailController, 'Email'),
                _profileField(phoneController, 'Nomor handphone'),
                _profileField(addressController, 'Alamat'),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final saved = await context.read<AuthProvider>().updateProfile(
                name: nameController.text,
                email: emailController.text,
                phone: phoneController.text,
                address: addressController.text,
              );
              if (!context.mounted) return;
              if (saved) {
                Navigator.pop(dialogContext);
              } else {
                _showMessage(
                  context,
                  context.read<AuthProvider>().errorMessage ??
                      'Profil tidak berhasil disimpan.',
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
  }

  Widget _profileField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
        validator: (value) {
          if ((label == 'Nama' || label == 'Email') &&
              (value == null || value.trim().isEmpty)) {
            return '$label wajib diisi';
          }
          if (label == 'Email' && !(value?.contains('@') ?? false)) {
            return 'Masukkan email yang valid';
          }
          return null;
        },
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    const developers = [
      ('Abizar Gifari', 'UI/UX Design'),
      ('Nanda Putri Aulia', 'Database'),
      ('Mayang Dwi Virgina', 'Frontend'),
      ('Nur Nabila Ridha Islami', 'Backend'),
    ];
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Row(
          children: [
            RoastTradeLogo(size: 36),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Tentang RoastTrade',
                style: TextStyle(
                  color: _espresso,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tentang Aplikasi',
                style: TextStyle(
                  color: _espresso,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Aplikasi Penjualan Biji Kopi',
                style: TextStyle(color: Colors.black87, fontSize: 14),
              ),
              const SizedBox(height: 14),
              const Text(
                'Tim Pengembang',
                style: TextStyle(
                  color: _espresso,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              ...developers.map(
                (member) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.person_outline, size: 17, color: _amber),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${member.$1} (${member.$2})',
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: FilledButton.styleFrom(
              backgroundColor: _espresso,
              foregroundColor: Colors.white,
            ),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    try {
      await context.read<AuthProvider>().logout();
      if (!context.mounted) return;
      context.read<CartProvider>().resetForLogout();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const SplashScreen()),
        (_) => false,
      );
    } catch (error) {
      if (!context.mounted) return;
      _showMessage(
        context,
        error.toString().replaceFirst('Exception: ', ''),
      );
    }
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
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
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
                  Text(
                    user?.name ?? 'Pengguna RoastTrade',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    user?.email ?? '',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 18),
                  OutlinedButton(
                    onPressed: user == null
                        ? null
                        : () => _editProfile(context, user),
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
                    onTap: user == null
                        ? null
                        : () => _editProfile(context, user),
                  ),
                  const Divider(height: 1, indent: 70),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.location_on_outlined,
                    title: 'Alamat Pengiriman',
                    subtitle: 'Kelola alamat pengiriman',
                    onTap: user == null
                        ? null
                        : () => _editProfile(context, user),
                  ),
                  const Divider(height: 1, indent: 70),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.shopping_bag_outlined,
                    title: 'Pesanan Saya',
                    subtitle: 'Lihat riwayat pesanan',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const OrderHistoryScreen(),
                      ),
                    ),
                  ),
                  const Divider(height: 1, indent: 70),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.favorite_border,
                    title: 'Produk Favorit',
                    subtitle: 'Produk yang kamu sukai',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const FavoriteScreen(),
                      ),
                    ),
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
                    subtitle: 'Informasi aplikasi & tim pengembang',
                    onTap: () => _showAboutDialog(context),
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
                              _logout(context);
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
