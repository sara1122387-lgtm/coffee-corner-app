import 'package:flutter/material.dart';

import '../cart/managers/cart_manager.dart';
import '../products/screens/products_screen.dart';
import '../auth/screen/profile_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late final CartManager _cartManager = CartManager();

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
  }

  @override
  void dispose() {
    _cartManager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ProductsScreen(
      cartManager: _cartManager,
      onProfilePressed: _openProfile,
    );
  }
}
