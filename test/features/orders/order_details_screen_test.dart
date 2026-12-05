import 'package:coffee_corner_app/features/orders/models/order.dart';
import 'package:coffee_corner_app/features/orders/models/order_item.dart';
import 'package:coffee_corner_app/features/orders/models/order_creation_result.dart';
import 'package:coffee_corner_app/features/orders/screens/order_details_screen.dart';
import 'package:coffee_corner_app/features/orders/services/order_service.dart';
import 'package:coffee_corner_app/shared/models/cart_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeOrderService implements OrderService {
  final Future<Order?> Function(String orderId) fetchOrder;

  FakeOrderService({required this.fetchOrder});

  @override
  Future<Order?> fetchOrderDetails(String orderId) => fetchOrder(orderId);

  @override
  Future<List<Order>> fetchMyOrders() async => [];

  @override
  Future<OrderCreationResult> createOrder(List<CartItem> items) async {
    throw UnimplementedError();
  }
}

Order createTestOrder() {
  return Order(
    id: 'order-001',
    userId: 'user-001',
    totalPrice: 13500,
    status: 'preparing',
    createdAt: DateTime(2026, 12, 5),
    items: const [
      OrderItem(
        id: 'item-001',
        productId: 'coffee-001',
        productName: 'Latte',
        unitPrice: 6500,
        quantity: 2,
        selectedSize: 'Medium',
        sugarLevel: 'Regular',
        selectedAddOns: [OrderAddOn(name: 'Caramel', price: 500)],
      ),
    ],
  );
}

void main() {
  Widget createTestApp(OrderService service) {
    return MaterialApp(
      home: OrderDetailsScreen(orderId: 'order-001', orderService: service),
    );
  }

  testWidgets('displays order details and its items', (tester) async {
    final service = FakeOrderService(
      fetchOrder: (_) async => createTestOrder(),
    );

    await tester.pumpWidget(createTestApp(service));
    await tester.pumpAndSettle();

    expect(find.text('Order Details'), findsOneWidget);
    expect(find.text('Order #order-001'), findsOneWidget);
    expect(find.text('Status: preparing'), findsOneWidget);
    expect(find.text('Total: 13500 IQD'), findsOneWidget);

    expect(find.text('Latte'), findsOneWidget);
    expect(find.text('Size: Medium'), findsOneWidget);
    expect(find.text('Sugar: Regular'), findsOneWidget);
    expect(find.text('Add-ons: Caramel (500 IQD)'), findsOneWidget);
    expect(find.text('Quantity: 2'), findsOneWidget);
    expect(find.text('Unit price: 6500 IQD'), findsOneWidget);
    expect(find.text('Subtotal: 13000 IQD'), findsOneWidget);
  });

  testWidgets('displays not found when order does not exist', (tester) async {
    final service = FakeOrderService(fetchOrder: (_) async => null);

    await tester.pumpWidget(createTestApp(service));
    await tester.pumpAndSettle();

    expect(find.text('Order not found.'), findsOneWidget);
  });

  testWidgets('displays empty item message when order has no items', (
    tester,
  ) async {
    final order = Order(
      id: 'order-001',
      userId: 'user-001',
      totalPrice: 5000,
      status: 'pending',
      createdAt: DateTime(2026, 12, 5),
    );

    final service = FakeOrderService(fetchOrder: (_) async => order);

    await tester.pumpWidget(createTestApp(service));
    await tester.pumpAndSettle();

    expect(find.text('No item details available.'), findsOneWidget);
  });

  testWidgets('allows retry after loading fails', (tester) async {
    var attempts = 0;

    final service = FakeOrderService(
      fetchOrder: (_) async {
        attempts++;

        if (attempts == 1) {
          throw Exception('Network error');
        }

        return createTestOrder();
      },
    );

    await tester.pumpWidget(createTestApp(service));
    await tester.pumpAndSettle();

    expect(find.text('Could not load order details.'), findsOneWidget);

    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(find.text('Order #order-001'), findsOneWidget);
  });
}
