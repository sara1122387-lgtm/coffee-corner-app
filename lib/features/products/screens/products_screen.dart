import 'package:flutter/material.dart';

import '../models/product.dart';

import 'package:coffee_corner_app/shared/models/cart_item.dart';
import 'package:coffee_corner_app/core/theme/app_colors.dart';

import '../services/product_service.dart';
import 'product_details_screen.dart';
import '../../cart/managers/cart_manager.dart';
import '../../cart/screens/cart_screen.dart';

class ProductsScreen extends StatefulWidget {
  final CartManager cartManager;
  final VoidCallback? onProfilePressed;

  const ProductsScreen({
    super.key,
    required this.cartManager,
    this.onProfilePressed,
  });

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late Future<List<Product>> _productsFuture;

  @override
  void initState() {
    super.initState();
    _productsFuture = ProductService().fetchProducts();
  }

  Future<void> _reload() {
    final future = ProductService().fetchProducts();
    setState(() {
      _productsFuture = future;
    });
    // Keeps the pull-to-refresh spinner until loading finishes.
    return future.then((_) {}, onError: (_) {});
  }

  Future<void> _openDetails(Product p) async {
    final result = await Navigator.push<CartItem>(
      context,
      MaterialPageRoute(builder: (_) => ProductDetailsScreen(product: p)),
    );
    if (result != null && mounted) {
      widget.cartManager.addItem(result);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${result.productName} added to cart')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          if (widget.onProfilePressed != null)
            IconButton(
              icon: const Icon(Icons.person_outline),
              tooltip: 'My Profile',
              onPressed: widget.onProfilePressed,
            ),
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            tooltip: 'My Cart',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CartScreen(cartManager: widget.cartManager),
                ),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Product>>(
        future: _productsFuture,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return _MessageView(
              icon: Icons.error_outline,
              title: 'Could not load products',
              message: 'Please check your connection and try again.',
              actionLabel: 'Retry',
              onAction: _reload,
            );
          }
          final products = snap.data ?? const <Product>[];
          if (products.isEmpty) {
            return _MessageView(
              icon: Icons.coffee_outlined,
              title: 'No products yet',
              message: 'There is nothing to show right now.',
              actionLabel: 'Refresh',
              onAction: _reload,
            );
          }
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: products.length,
              itemBuilder: (_, i) {
                final p = products[i];
                return _ProductCard(
                  product: p,
                  onTap: p.isAvailable ? () => _openDetails(p) : null,
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;

  const _ProductCard({required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = product;
    final textTheme = Theme.of(context).textTheme;
    final String? description = p.description;
    final String? category = p.category;
    final hasDescription = description != null && description.trim().isNotEmpty;
    final hasCategory = category != null && category.trim().isNotEmpty;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: Opacity(
        opacity: p.isAvailable ? 1 : 0.6,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ProductImage(imageUrl: p.imageUrl),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hasCategory) ...[
                        Text(
                          category.trim(),
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                      ],
                      Text(
                        p.name,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (hasDescription) ...[
                        const SizedBox(height: 4),
                        Text(
                          description.trim(),
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${p.price} IQD',
                              style: textTheme.titleSmall?.copyWith(
                                color: p.isAvailable
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (p.isAvailable)
                            const Icon(Icons.chevron_right)
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.error.withAlpha(30),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Unavailable',
                                style: TextStyle(
                                  color: AppColors.error,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  final String? imageUrl;

  const _ProductImage({required this.imageUrl});

  static const double _size = 84;

  bool get _isValidUrl {
    final url = imageUrl?.trim();
    if (url == null || url.isEmpty) return false;
    final uri = Uri.tryParse(url);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  Widget _placeholder() {
    return Container(
      width: _size,
      height: _size,
      color: AppColors.primary.withAlpha(30),
      child: const Icon(Icons.local_cafe_outlined, color: AppColors.primary),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: _size,
        height: _size,
        child: _isValidUrl
            ? Image.network(
                imageUrl!.trim(),
                width: _size,
                height: _size,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return _placeholder();
                },
                errorBuilder: (_, __, ___) => _placeholder(),
              )
            : _placeholder(),
      ),
    );
  }
}

class _MessageView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  const _MessageView({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.textSecondary),
            const SizedBox(height: 12),
            Text(
              title,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.refresh),
              label: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}