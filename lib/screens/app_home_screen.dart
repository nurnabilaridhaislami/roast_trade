import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'catalog_screen.dart';
import 'staff_dashboard_screen.dart';
import 'splash_screen.dart';

class AppHomeScreen extends StatelessWidget {
  const AppHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    if (user == null) return const SplashScreen();
    return user.isAdmin
        ? const StaffDashboardScreen()
        : const CatalogScreen();
  }
}
