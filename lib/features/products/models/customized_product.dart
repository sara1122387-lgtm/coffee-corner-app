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
}