import 'dart:async';

import 'package:coffee_corner_app/features/cart/managers/cart_manager.dart';
import 'package:coffee_corner_app/features/orders/models/order_creation_result.dart';
import 'package:coffee_corner_app/features/orders/screens/checkout_screen.dart';
import 'package:coffee_corner_app/shared/models/cart_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late CartManager cartManager;

  final successResult = OrderCreationResult(
    orderId: 'order-001',
    userId: 'user-001',
    totalPrice: 7500,
    status: 'pending',
    itemCount: 1,
  );

  setUp(() {
    cartManager = CartManager();
    cartManager.addItem(
      CartItem(
        productId: 'coffee-001',
        productName: 'Latte',
        basePrice: 5000,
        selectedSize: 'Medium',
        sizePriceDelta: 1000,
        sugarLevel: 'Regular',
        selectedAddOns: const [CartAddOn(name: 'Caramel', price: 500)],
        quantity: 1,
      ),
    );
  });

  tearDown(() {
    cartManager.dispose();
  });

  Widget createTestApp({
    required Future<OrderCreationResult> Function(List<CartItem>) createOrder,
  }) {
    return MaterialApp(
      home: CheckoutScreen(cartManager: cartManager, createOrder: createOrder),
    );
  }

  testWidgets('displays cart items and total price', (tester) async {
    await tester.pumpWidget(
      createTestApp(createOrder: (_) async => successResult),
    );

    expect(find.text('Latte'), findsOneWidget);
    expect(find.text('Size: Medium'), findsOneWidget);
    expect(find.text('Sugar: Regular'), findsOneWidget);
    expect(find.text('Add-ons: Caramel'), findsOneWidget);
    expect(find.text('Subtotal: 6500 IQD'), findsOneWidget);
    expect(find.text('Total: 6500 IQD'), findsOneWidget);
    expect(find.text('Confirm Order'), findsOneWidget);
  });

  testWidgets('keeps cart items when order creation fails', (tester) async {
    await tester.pumpWidget(
      createTestApp(
        createOrder: (_) async {
          throw Exception('Network error');
        },
      ),
    );

    await tester.tap(find.text('Confirm Order'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(cartManager.items, hasLength(1));
    expect(find.text('Latte'), findsOneWidget);
    expect(find.textContaining('Could not place your order'), findsOneWidget);
  });

  testWidgets('clears cart and shows success after order creation', (
    tester,
  ) async {
    await tester.pumpWidget(
      createTestApp(createOrder: (_) async => successResult),
    );

    await tester.tap(find.text('Confirm Order'));
    await tester.pumpAndSettle();

    expect(cartManager.items, isEmpty);
    expect(find.text('Order Placed Successfully!'), findsOneWidget);
    expect(find.text('order-001'), findsOneWidget);
    expect(find.text('7500 IQD'), findsOneWidget);
  });

  testWidgets('disables confirmation while request is pending', (tester) async {
    final completer = Completer<OrderCreationResult>();

    await tester.pumpWidget(
      createTestApp(createOrder: (_) => completer.future),
    );

    await tester.tap(find.text('Confirm Order'));
    await tester.pump();

    final button = tester.widget<FilledButton>(find.byType(FilledButton));

    expect(button.onPressed, isNull);
    expect(cartManager.items, hasLength(1));

    completer.complete(successResult);
    await tester.pumpAndSettle();

    expect(cartManager.items, isEmpty);
  });
}
