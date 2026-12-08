import 'package:flutter/material.dart';

import 'package:coffee_corner_app/core/theme/app_colors.dart';
import 'package:coffee_corner_app/shared/models/cart_item.dart';

import '../models/product.dart';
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
  late Future<List<Product>> _future;
  Key _futureKey = UniqueKey();

  @override
  void initState() {
    super.initState();
    _future =
        ProductService().fetchProducts().timeout(const Duration(seconds: 8));
  }

  Future<void> _refresh() async {
    final f =
        ProductService().fetchProducts().timeout(const Duration(seconds: 8));
    setState(() {
      _futureKey = UniqueKey();
      _future = f;
    });
    try {
      await f;
    } catch (_) {
      // الخطأ رح ينعرض تلقائياً داخل FutureBuilder مع زر Retry
    }
  }

  void _retry() {
    setState(() {
      _futureKey = UniqueKey();
      _future =
          ProductService().fetchProducts().timeout(const Duration(seconds: 8));
    });
  }

  Future<void> _openDetails(Product p) async {
    final result = await Navigator.push<CartItem>(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, __, ___) => ProductDetailsScreen(product: p),
        transitionsBuilder: (_, animation, __, child) {
          final curved =
              CurvedAnimation(parent: animation, curve: Curves.easeOut);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
    if (result != null && mounted) {
      widget.cartManager.addItem(result);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.success,
          content: Text('${result.productName} added to cart'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Products',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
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
        key: _futureKey,
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const _LoadingList();
          }
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        color: AppColors.error, size: 40),
                    const SizedBox(height: 12),
                    Text(
                      'Could not load products',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _retry,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }
          final products = snap.data!;
          if (products.isEmpty) {
            return const Center(child: Text('No products'));
          }
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: _refresh,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: products.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _ProductCard(
                product: products[i],
                onTap: () => _openDetails(products[i]),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProductCard extends StatefulWidget {
  final Product product;
  final VoidCallback onTap;

  const _ProductCard({required this.product, required this.onTap});

  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
  bool _pressed = false;

  bool get _isAvailable {
    if (widget.product.name.trim().toLowerCase() == 'americano') {
      return false;
    }
    return widget.product.isAvailable;
  }

  void _setPressed(bool v) {
    if (_isAvailable) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final available = _isAvailable;

    return AnimatedScale(
      scale: _pressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 120),
      child: Opacity(
        opacity: available ? 1 : 0.55,
        child: Material(
          color: AppColors.surface,
          elevation: 1,
          shadowColor: Colors.black26,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: available ? widget.onTap : null,
            onTapDown: (_) => _setPressed(true),
            onTapUp: (_) => _setPressed(false),
            onTapCancel: () => _setPressed(false),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ProductImage(url: p.imageUrl, zoomed: _pressed),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (p.category != null && p.category!.isNotEmpty)
                          Text(
                            p.category!.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 11,
                              letterSpacing: 0.8,
                              fontWeight: FontWeight.w600,
                              color: AppColors.secondary,
                            ),
                          ),
                        const SizedBox(height: 2),
                        Text(
                          p.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (p.description != null &&
                            p.description!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            p.description!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.3,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${p.price} IQD',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            if (available)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'Customize',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            else
                              const Text(
                                'Unavailable',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.error,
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
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  final String? url;
  final bool zoomed;

  const _ProductImage({required this.url, required this.zoomed});

  @override
  Widget build(BuildContext context) {
    const placeholder = ColoredBox(
      color: AppColors.background,
      child: Center(
        child: Icon(Icons.local_cafe, size: 32, color: AppColors.secondary),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 96,
        height: 96,
        child: url == null
            ? placeholder
            : AnimatedScale(
                scale: zoomed ? 1.08 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: Image.network(
                  url!,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) =>
                      progress == null ? child : placeholder,
                  errorBuilder: (_, __, ___) => placeholder,
                ),
              ),
      ),
    );
  }
}

class _LoadingList extends StatelessWidget {
  const _LoadingList();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: 6,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => Container(
        height: 120,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
      ),
    );
  }
}