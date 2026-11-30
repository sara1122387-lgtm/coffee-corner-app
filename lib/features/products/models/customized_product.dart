import 'package:coffee_corner_app/shared/models/cart_item.dart';
import 'product.dart';

enum SugarLevel { noSugar, low, regular, extra }

class CustomizedProduct {
  final Product product;
  final ProductSize? size;
  final SugarLevel sugar;
  final List<ProductAddOn> addOns;
  final int quantity;

  CustomizedProduct({
    required this.product,
    this.size,
    required this.sugar,
    required this.addOns,
    this.quantity = 1,
  });

  int get finalUnitPrice =>
      product.price +
      (size?.priceDelta ?? 0) +
      addOns.fold<int>(0, (sum, a) => sum + a.price);

  String get sugarLabel => switch (sugar) {
        SugarLevel.noSugar => 'No sugar',
        SugarLevel.low => 'Low sugar',
        SugarLevel.regular => 'Regular',
        SugarLevel.extra => 'Extra sugar',
      };

  CartItem toCartItem() => CartItem(
        productId: product.id,
        productName: product.name,
        basePrice: product.price,
        selectedSize: size?.name,
        sizePriceDelta: size?.priceDelta ?? 0,
        sugarLevel: sugarLabel,
        selectedAddOns: [
          for (final a in addOns) CartAddOn(name: a.name, price: a.price),
        ],
        quantity: quantity,
      );
}