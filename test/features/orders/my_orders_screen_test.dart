import 'dart:async';

import 'package:coffee_corner_app/features/orders/models/order.dart';
import 'package:coffee_corner_app/features/orders/models/order_creation_result.dart';
import 'package:coffee_corner_app/features/orders/services/order_service.dart';
import 'package:coffee_corner_app/features/orders/screens/my_orders_screen.dart';
import 'package:coffee_corner_app/shared/models/cart_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeOrderService implements OrderService {
  final Future<List<Order>> Function() fetchOrders;

  FakeOrderService({required this.fetchOrders});

  @override
  Future<List<Order>> fetchMyOrders() => fetchOrders();

  @override
  Future<Order?> fetchOrderDetails(String orderId) async => null;

  @override
  Future<OrderCreationResult> createOrder(List<CartItem> items) async {
    throw UnimplementedError();
  }
}

Order createTestOrder() {
  return Order(
    id: 'order-001',
    userId: 'user-001',
    totalPrice: 7500,
    status: 'pending',
    createdAt: DateTime(2026, 12, 5),
  );
}

void main() {
  Widget createTestApp(OrderService service) {
    return MaterialApp(home: MyOrdersScreen(orderService: service));
  }

  testWidgets('displays loading indicator while orders are loading', (
    tester,
  ) async {
    final completer = Completer<List<Order>>();

    final service = FakeOrderService(fetchOrders: () => completer.future);

    await tester.pumpWidget(createTestApp(service));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete([]);
    await tester.pumpAndSettle();
  });

  testWidgets('displays orders after successful loading', (tester) async {
    final service = FakeOrderService(
      fetchOrders: () async => [createTestOrder()],
    );

    await tester.pumpWidget(createTestApp(service));
    await tester.pumpAndSettle();

    expect(find.text('My Orders'), findsOneWidget);
    expect(find.text('Order #order-00'), findsOneWidget);
    expect(find.text('Status: pending'), findsOneWidget);
    expect(find.text('Total: 7500 IQD'), findsOneWidget);
  });

  testWidgets('displays empty state when there are no orders', (tester) async {
    final service = FakeOrderService(fetchOrders: () async => []);

    await tester.pumpWidget(createTestApp(service));
    await tester.pumpAndSettle();

    expect(find.text('You have no orders yet.'), findsOneWidget);
  });

  testWidgets('allows retry after loading fails', (tester) async {
    var attempts = 0;

    final service = FakeOrderService(
      fetchOrders: () async {
        attempts++;

        if (attempts == 1) {
          throw Exception('Network error');
        }

        return [createTestOrder()];
      },
    );

    await tester.pumpWidget(createTestApp(service));
    await tester.pumpAndSettle();

    expect(find.text('Could not load your orders.'), findsOneWidget);
    expect(find.text('Try Again'), findsOneWidget);

    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(find.text('Order #order-00'), findsOneWidget);
  });
}
