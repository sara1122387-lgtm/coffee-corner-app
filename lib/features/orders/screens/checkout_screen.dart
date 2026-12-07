import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../cart/managers/cart_manager.dart';

import '../../../shared/models/cart_item.dart';
import '../models/order_creation_result.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final CartManager cartManager;
  final Future<OrderCreationResult> Function(List<CartItem>) createOrder;

  const CheckoutScreen({
    super.key,
    required this.cartManager,
    required this.createOrder,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _isSubmitting = false;

  Future<void> _placeOrder() async {
    if (_isSubmitting || widget.cartManager.items.isEmpty) return;

    setState(() => _isSubmitting = true);

    try {
      final result = await widget.createOrder(widget.cartManager.items);

      if (!mounted) return;

      // Clear the cart only after the server confirms order creation.
      widget.cartManager.clear();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => OrderSuccessScreen(result: result)),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not place your order: $error'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListenableBuilder(
        listenable: widget.cartManager,
        builder: (context, child) {
          final items = widget.cartManager.items;

          if (items.isEmpty) {
            return const Center(child: Text('Your cart is empty.'));
          }

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = items[index];

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.productName,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text('Size: ${item.selectedSize ?? 'Standard'}'),
                            Text('Sugar: ${item.sugarLevel}'),
                            if (item.selectedAddOns.isNotEmpty)
                              Text(
                                'Add-ons: ${item.selectedAddOns.map((addOn) => addOn.name).join(', ')}',
                              ),
                            Text('Quantity: ${item.quantity}'),
                            const SizedBox(height: 8),
                            Text('Subtotal: ${item.totalPrice} IQD'),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                color: Theme.of(context).colorScheme.surface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Total: ${widget.cartManager.totalPrice} IQD',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _isSubmitting ? null : _placeOrder,
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Confirm Order'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
