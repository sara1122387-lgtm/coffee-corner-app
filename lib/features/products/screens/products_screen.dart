import 'package:flutter/material.dart';

import '../models/product.dart';

import 'package:coffee_corner_app/shared/models/cart_item.dart';

import '../services/product_service.dart';
import 'product_details_screen.dart';
import '../../cart/managers/cart_manager.dart';
import '../../cart/screens/cart_screen.dart';

class ProductsScreen extends StatelessWidget {
  final CartManager cartManager;
  final VoidCallback? onProfilePressed;

  const ProductsScreen({
    super.key,
    required this.cartManager,
    this.onProfilePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          if (onProfilePressed != null)
            IconButton(
              icon: const Icon(Icons.person_outline),
              tooltip: 'My Profile',
              onPressed: onProfilePressed,
            ),
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            tooltip: 'My Cart',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CartScreen(cartManager: cartManager),
                ),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Product>>(
        future: ProductService().fetchProducts(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          final products = snap.data!;
          if (products.isEmpty) {
            return const Center(child: Text('No products'));
          }
          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (_, i) {
              final p = products[i];
              return ListTile(
                enabled: p.isAvailable,
                title: Text(p.name),
                subtitle: Text('${p.price} IQD'),
                trailing: p.isAvailable ? null : const Text('Unavailable'),
                onTap: () async {
                  final result = await Navigator.push<CartItem>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailsScreen(product: p),
                    ),
                  );
                  if (result != null && context.mounted) {
                    cartManager.addItem(result);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${result.productName} added to cart'),
                      ),
                    );
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}
