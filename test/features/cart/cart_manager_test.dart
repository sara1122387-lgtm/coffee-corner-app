import 'package:flutter_test/flutter_test.dart';
import 'package:coffee_corner_app/features/cart/managers/cart_manager.dart';
import 'package:coffee_corner_app/shared/models/cart_item.dart';

void main() {
  late CartManager cart;

  CartItem createItem({
    String productId = 'coffee-001',
    String size = 'Medium',
    String sugar = 'Regular',
    int quantity = 1,
  }) {
    return CartItem(
      productId: productId,
      productName: 'Latte',
      basePrice: 5000,
      selectedSize: size,
      sizePriceDelta: 1000,
      sugarLevel: sugar,
      selectedAddOns: const [CartAddOn(name: 'Caramel', price: 500)],
      quantity: quantity,
    );
  }

  setUp(() {
    cart = CartManager();
  });

  tearDown(() {
    cart.dispose();
  });

  group('CartManager', () {
    test('adds a new item', () {
      cart.addItem(createItem());

      expect(cart.items.length, 1);
      expect(cart.itemCount, 1);
      expect(cart.totalPrice, 6500);
    });

    test('merges items with the same configuration', () {
      cart.addItem(createItem(quantity: 1));
      cart.addItem(createItem(quantity: 2));

      expect(cart.items.length, 1);
      expect(cart.items.first.quantity, 3);
      expect(cart.itemCount, 3);
      expect(cart.totalPrice, 19500);
    });

    test('keeps different configurations separate', () {
      cart.addItem(createItem());
      cart.addItem(createItem(sugar: 'Low sugar'));

      expect(cart.items.length, 2);
      expect(cart.itemCount, 2);
    });

    test('updates item quantity', () {
      cart.addItem(createItem());

      cart.updateQuantity(0, 3);

      expect(cart.items.first.quantity, 3);
      expect(cart.totalPrice, 19500);
    });

    test('rejects quantity below one', () {
      cart.addItem(createItem());

      expect(() => cart.updateQuantity(0, 0), throwsArgumentError);
    });

    test('removes an item', () {
      cart.addItem(createItem());
      cart.removeItemAt(0);

      expect(cart.items, isEmpty);
      expect(cart.itemCount, 0);
      expect(cart.totalPrice, 0);
    });

    test('clears all items', () {
      cart.addItem(createItem());
      cart.addItem(createItem(sugar: 'Extra sugar'));

      cart.clear();

      expect(cart.items, isEmpty);
      expect(cart.itemCount, 0);
      expect(cart.totalPrice, 0);
    });

    test('does not expose a modifiable items list', () {
      expect(() => cart.items.add(createItem()), throwsUnsupportedError);
    });
  });
}
