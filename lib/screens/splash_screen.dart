import 'package:flutter/material.dart';

import 'login_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  static const Color _espresso = Color(0xFF2B1008);
  static const Color _darkRoast = Color(0xFF1C0E0A);
  static const Color _amber = Color(0xFFD98A29);
  static const Color _cream = Color(0xFFFAF4EE);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_espresso, _darkRoast],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(flex: 2),
                Image.asset(
                  'assets/images/logo_roasttrade.png',
                  width: 250,
                  height: 250,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.local_cafe,
                      size: 76,
                      color: _amber,
                    );
                  },
                ),
                const SizedBox(height: 18),
                const Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Roast',
                        style: TextStyle(color: Colors.white),
                      ),
                      TextSpan(
                        text: 'Trade',
                        style: TextStyle(color: _amber),
                      ),
                    ],
                  ),
                  style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'S P E C I A L T Y   C O F F E E',
                  style: TextStyle(color: _cream, fontSize: 12),
                ),
                const Spacer(flex: 2),
                const Text(
                  'Selamat Datang',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Biji Kopi Pilihan Terbaik dari Petani Lokal ke Cangkir Anda',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _cream, fontSize: 16, height: 1.5),
                ),
                const Spacer(flex: 3),
                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) => const LoginScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Mulai Jelajahi'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _amber,
                      foregroundColor: Colors.white,
                      textStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Versi 1.0 • Specialty Coffee Trade',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
