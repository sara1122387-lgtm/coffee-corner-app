import 'package:flutter/material.dart';

import '../../../shared/models/cart_item.dart';
import '../../orders/screens/checkout_screen.dart';
import '../../orders/services/order_service.dart';
import '../../orders/screens/my_orders_screen.dart';
import '../managers/cart_manager.dart';

class CartScreen extends StatelessWidget {
  final CartManager cartManager;

  const CartScreen({super.key, required this.cartManager});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        actions: [
          IconButton(
            tooltip: 'My Orders',
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => MyOrdersScreen()),
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: cartManager,
        builder: (context, child) {
          final items = cartManager.items;

          if (items.isEmpty) {
            return const Center(child: Text('Your cart is empty'));
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];

                    return _CartItemCard(
                      item: item,
                      onIncrease: () {
                        cartManager.updateQuantity(index, item.quantity + 1);
                      },
                      onDecrease: () {
                        if (item.quantity > 1) {
                          cartManager.updateQuantity(index, item.quantity - 1);
                        }
                      },
                      onRemove: () {
                        cartManager.removeItemAt(index);
                      },
                    );
                  },
                ),
              ),
              _CartSummary(cartManager: cartManager),
            ],
          );
        },
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItem item;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onRemove;

  const _CartItemCard({
    required this.item,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.productName,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Remove item',
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Size: ${item.selectedSize ?? 'Standard'}'),
            Text('Sugar: ${item.sugarLevel}'),
            if (item.selectedAddOns.isNotEmpty)
              Text(
                'Add-ons: ${item.selectedAddOns.map((addOn) => addOn.name).join(', ')}',
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  '${item.unitPrice} IQD',
                  style: theme.textTheme.titleSmall,
                ),
                const Spacer(),
                IconButton(
                  onPressed: onDecrease,
                  icon: const Icon(Icons.remove_circle_outline),
                  tooltip: 'Decrease quantity',
                ),
                Text('${item.quantity}'),
                IconButton(
                  onPressed: onIncrease,
                  icon: const Icon(Icons.add_circle_outline),
                  tooltip: 'Increase quantity',
                ),
              ],
            ),
            Text(
              'Subtotal: ${item.totalPrice} IQD',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _CartSummary extends StatelessWidget {
  final CartManager cartManager;

  const _CartSummary({required this.cartManager});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Items: ${cartManager.itemCount}'),
          const SizedBox(height: 8),
          Text(
            'Total: ${cartManager.totalPrice} IQD',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CheckoutScreen(
                    cartManager: cartManager,
                    createOrder: OrderService().createOrder,
                  ),
                ),
              );
            },
            child: const Text('Proceed to Checkout'),
          ),
        ],
      ),
    );
  }
}
