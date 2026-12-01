import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/supabase_config.dart';
import 'features/products/screens/products_screen.dart';
import 'features/cart/managers/cart_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  final cartManager = CartManager();

  runApp(
    MaterialApp(
      home: ProductsScreen(cartManager: cartManager),
      debugShowCheckedModeBanner: false,
    ),
  );
}
