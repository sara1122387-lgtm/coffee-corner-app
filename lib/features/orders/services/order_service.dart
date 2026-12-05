import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../shared/models/cart_item.dart';
import '../models/order.dart';
import '../models/order_creation_result.dart';

class OrderService {
  final SupabaseClient _supabase;

  OrderService({SupabaseClient? supabase})
    : _supabase = supabase ?? Supabase.instance.client;

  String get _currentUserId {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw StateError('You must be signed in to access orders.');
    }

    return user.id;
  }

  /// Creates an order using the trusted server-side RPC.
  Future<OrderCreationResult> createOrder(List<CartItem> items) async {
    if (items.isEmpty) {
      throw ArgumentError('Cannot create an order with an empty cart.');
    }

    _currentUserId;

    final orderItems = items.map((item) => item.toOrderJson()).toList();

    final response = await _supabase.rpc(
      'create_order',
      params: {'p_items': orderItems},
    );

    if (response is! Map) {
      throw const FormatException(
        'The server returned an invalid order response.',
      );
    }

    return OrderCreationResult.fromJson(Map<String, dynamic>.from(response));
  }

  /// Fetches the current user's orders, newest first.
  Future<List<Order>> fetchMyOrders() async {
    final userId = _currentUserId;

    final response = await _supabase
        .from('orders')
        .select('id, user_id, total_price, status, created_at')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return response
        .map((order) => Order.fromJson(Map<String, dynamic>.from(order)))
        .toList();
  }

  /// Fetches one order and its items for the current user.
  Future<Order?> fetchOrderDetails(String orderId) async {
    final userId = _currentUserId;

    final order = await _supabase
        .from('orders')
        .select('id, user_id, total_price, status, created_at')
        .eq('id', orderId)
        .eq('user_id', userId)
        .maybeSingle();

    if (order == null) {
      return null;
    }

    final items = await _supabase
        .from('order_items')
        .select(
          'id, order_id, product_id, product_name, unit_price, '
          'quantity, selected_size, sugar_level, '
          'selected_add_ons, created_at',
        )
        .eq('order_id', orderId)
        .order('created_at');

    return Order.fromJson({
      ...Map<String, dynamic>.from(order),
      'items': items,
    });
  }
}
