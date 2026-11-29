import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/customized_product.dart';
import '../services/product_service.dart';
import 'product_details_screen.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: FutureBuilder<List<Product>>(
        future: ProductService().fetchProducts(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return const Center(child: Text('Something went wrong'));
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
                trailing:
                    p.isAvailable ? null : const Text('Unavailable'),
                onTap: () async {
                  final result = await Navigator.push<CustomizedProduct>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailsScreen(product: p),
                    ),
                  );
                  if (result != null && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(
                          '${result.product.name}: ${result.finalUnitPrice} IQD'),
                    ));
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