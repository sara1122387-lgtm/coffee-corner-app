import 'package:flutter_test/flutter_test.dart';
import 'package:coffee_corner_app/features/products/models/product.dart';
import 'package:coffee_corner_app/features/products/models/customized_product.dart';

void main() {
  final medium = ProductSize(name: 'Medium', priceDelta: 1000);
  final caramel = ProductAddOn(name: 'Caramel', price: 500);
  final shot = ProductAddOn(name: 'Extra Shot', price: 1000);

  final coffee = Product(
    id: '1',
    name: 'Test Coffee',
    price: 5000,
    isAvailable: true,
    sizes: [medium],
    addOns: [caramel, shot],
  );

  test('Test Coffee + Medium + Caramel + Extra Shot = 7500', () {
    final c = CustomizedProduct(
      product: coffee,
      size: medium,
      sugar: SugarLevel.regular,
      addOns: [caramel, shot],
    );
    expect(c.finalUnitPrice, 7500);
  });

  test('Sugar level does not change the price', () {
    for (final s in SugarLevel.values) {
      final c = CustomizedProduct(
        product: coffee,
        size: medium,
        sugar: s,
        addOns: [caramel, shot],
      );
      expect(c.finalUnitPrice, 7500);
    }
  });

  test('Product without sizes or add-ons uses base price', () {
    final water = Product(
      id: '3',
      name: 'Water',
      price: 1000,
      isAvailable: true,
      sizes: [],
      addOns: [],
    );
    final c = CustomizedProduct(
      product: water,
      sugar: SugarLevel.regular,
      addOns: [],
    );
    expect(c.finalUnitPrice, 1000);
  });
}