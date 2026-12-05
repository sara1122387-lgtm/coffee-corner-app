import 'package:coffee_corner_app/features/orders/models/order.dart';
import 'package:coffee_corner_app/features/orders/models/order_creation_result.dart';
import 'package:coffee_corner_app/features/orders/models/order_item.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OrderCreationResult.fromJson', () {
    test('parses the server response correctly', () {
      final result = OrderCreationResult.fromJson({
        'order_id': 'order-001',
        'user_id': 'user-001',
        'total_price': 7500,
        'status': 'pending',
        'item_count': 2,
      });

      expect(result.orderId, 'order-001');
      expect(result.userId, 'user-001');
      expect(result.totalPrice, 7500);
      expect(result.status, 'pending');
      expect(result.itemCount, 2);
    });

    test('converts numeric values to integers', () {
      final result = OrderCreationResult.fromJson({
        'order_id': 'order-002',
        'user_id': 'user-001',
        'total_price': 7500.0,
        'status': 'pending',
        'item_count': 2.0,
      });

      expect(result.totalPrice, 7500);
      expect(result.itemCount, 2);
    });
  });

  group('OrderItem.fromJson', () {
    test('parses item details and calculates subtotal', () {
      final item = OrderItem.fromJson({
        'id': 'item-001',
        'product_id': 'coffee-001',
        'product_name': 'Latte',
        'unit_price': 6500,
        'quantity': 2,
        'selected_size': 'Medium',
        'sugar_level': 'Regular',
        'selected_add_ons': [
          {'name': 'Caramel', 'price': 500},
        ],
      });

      expect(item.id, 'item-001');
      expect(item.productId, 'coffee-001');
      expect(item.productName, 'Latte');
      expect(item.unitPrice, 6500);
      expect(item.quantity, 2);
      expect(item.selectedSize, 'Medium');
      expect(item.sugarLevel, 'Regular');
      expect(item.selectedAddOns, hasLength(1));
      expect(item.selectedAddOns.first.name, 'Caramel');
      expect(item.selectedAddOns.first.price, 500);
      expect(item.totalPrice, 13000);
    });

    test('supports null product ID and size with no add-ons', () {
      final item = OrderItem.fromJson({
        'id': 'item-002',
        'product_id': null,
        'product_name': 'Custom Coffee',
        'unit_price': 4000,
        'quantity': 1,
        'selected_size': null,
        'sugar_level': 'No sugar',
        'selected_add_ons': null,
      });

      expect(item.productId, isNull);
      expect(item.selectedSize, isNull);
      expect(item.selectedAddOns, isEmpty);
      expect(item.totalPrice, 4000);
    });
  });

  group('Order.fromJson', () {
    test('parses order and nested items', () {
      final order = Order.fromJson({
        'id': 'order-001',
        'user_id': 'user-001',
        'total_price': 13500,
        'status': 'pending',
        'created_at': '2026-12-05T18:00:00Z',
        'items': [
          {
            'id': 'item-001',
            'product_id': 'coffee-001',
            'product_name': 'Latte',
            'unit_price': 6500,
            'quantity': 2,
            'selected_size': 'Medium',
            'sugar_level': 'Regular',
            'selected_add_ons': [
              {'name': 'Caramel', 'price': 500},
            ],
          },
        ],
      });

      expect(order.id, 'order-001');
      expect(order.userId, 'user-001');
      expect(order.totalPrice, 13500);
      expect(order.status, 'pending');
      expect(order.createdAt, DateTime.parse('2026-12-05T18:00:00Z'));
      expect(order.items, hasLength(1));
      expect(order.items.first.productName, 'Latte');
      expect(order.items.first.totalPrice, 13000);
    });

    test('supports an order without nested items', () {
      final order = Order.fromJson({
        'id': 'order-002',
        'user_id': 'user-001',
        'total_price': 5000,
        'status': 'completed',
        'created_at': '2026-12-05T18:00:00Z',
      });

      expect(order.items, isEmpty);
      expect(order.totalPrice, 5000);
    });
  });
}
