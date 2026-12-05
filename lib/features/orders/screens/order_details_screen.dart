import 'package:flutter/material.dart';

import '../models/order.dart';
import '../models/order_item.dart';
import '../services/order_service.dart';

class OrderDetailsScreen extends StatefulWidget {
  final String orderId;
  final OrderService orderService;

  const OrderDetailsScreen({
    super.key,
    required this.orderId,
    required this.orderService,
  });

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  late Future<Order?> _orderFuture;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  void _loadOrder() {
    _orderFuture = widget.orderService.fetchOrderDetails(widget.orderId);
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$day/$month/${local.year}';
  }

  Widget _buildOrderItem(OrderItem item) {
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
                'Add-ons: ${item.selectedAddOns.map((addOn) => '${addOn.name} (${addOn.price} IQD)').join(', ')}',
              ),
            Text('Quantity: ${item.quantity}'),
            const Divider(height: 20),
            Text('Unit price: ${item.unitPrice} IQD'),
            Text(
              'Subtotal: ${item.totalPrice} IQD',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order Details')),
      body: FutureBuilder<Order?>(
        future: _orderFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Could not load order details.'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () {
                        setState(_loadOrder);
                      },
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final order = snapshot.data;

          if (order == null) {
            return const Center(child: Text('Order not found.'));
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${order.id}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      Text('Date: ${_formatDate(order.createdAt)}'),
                      const SizedBox(height: 8),
                      Text('Status: ${order.status}'),
                      const SizedBox(height: 8),
                      Text(
                        'Total: ${order.totalPrice} IQD',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Order Items',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (order.items.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No item details available.'),
                  ),
                )
              else
                ...order.items.map(_buildOrderItem),
            ],
          );
        },
      ),
    );
  }
}
