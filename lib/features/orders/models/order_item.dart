class OrderAddOn {
  final String name;
  final int price;

  const OrderAddOn({required this.name, required this.price});

  factory OrderAddOn.fromJson(Map<String, dynamic> json) {
    return OrderAddOn(
      name: json['name'] as String,
      price: (json['price'] as num).toInt(),
    );
  }
}

class OrderItem {
  final String id;
  final String? productId;
  final String productName;
  final int unitPrice;
  final int quantity;
  final String? selectedSize;
  final String sugarLevel;
  final List<OrderAddOn> selectedAddOns;

  const OrderItem({
    required this.id,
    this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    this.selectedSize,
    required this.sugarLevel,
    required this.selectedAddOns,
  });

  int get totalPrice => unitPrice * quantity;

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    final addOns = json['selected_add_ons'] as List? ?? [];

    return OrderItem(
      id: json['id'] as String,
      productId: json['product_id'] as String?,
      productName: json['product_name'] as String,
      unitPrice: (json['unit_price'] as num).toInt(),
      quantity: (json['quantity'] as num).toInt(),
      selectedSize: json['selected_size'] as String?,
      sugarLevel: json['sugar_level'] as String,
      selectedAddOns: addOns
          .map(
            (addOn) =>
                OrderAddOn.fromJson(Map<String, dynamic>.from(addOn as Map)),
          )
          .toList(),
    );
  }
}
