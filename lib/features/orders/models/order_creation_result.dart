class OrderCreationResult {
  final String orderId;
  final String userId;
  final int totalPrice;
  final String status;
  final int itemCount;

  const OrderCreationResult({
    required this.orderId,
    required this.userId,
    required this.totalPrice,
    required this.status,
    required this.itemCount,
  });

  factory OrderCreationResult.fromJson(Map<String, dynamic> json) {
    return OrderCreationResult(
      orderId: json['order_id'] as String,
      userId: json['user_id'] as String,
      totalPrice: (json['total_price'] as num).toInt(),
      status: json['status'] as String,
      itemCount: (json['item_count'] as num).toInt(),
    );
  }
}
