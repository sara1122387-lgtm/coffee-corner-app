import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product.dart';

// Uses Supabase by default. Run with --dart-define=USE_MOCK=true for mock data.
class ProductService {
  static const bool useMock =
      bool.fromEnvironment('USE_MOCK', defaultValue: false);

  Future<List<Product>> fetchProducts() async {
    if (useMock) {
      await Future.delayed(const Duration(milliseconds: 500));
      return _mockRows.map(Product.fromJson).toList();
    }
    try {
      final rows =
          await Supabase.instance.client.from('products').select();
      debugPrint('PRODUCTS ROWS: $rows');
      return rows.map(Product.fromJson).toList();
    } catch (e, st) {
      debugPrint('PRODUCTS ERROR: $e');
      debugPrint('$st');
      rethrow;
    }
  }
}

final _sizes = [
  {'name': 'Small', 'price_delta': 0},
  {'name': 'Medium', 'price_delta': 1000},
  {'name': 'Large', 'price_delta': 2000},
];

final _addOns = [
  {'name': 'Caramel', 'price': 500},
  {'name': 'Extra Shot', 'price': 1000},
];

final List<Map<String, dynamic>> _mockRows = [
  {
    'id': '1',
    'name': 'Test Coffee',
    'description': 'Test',
    'category': 'Coffee',
    'price': 5000,
    'image_url': null,
    'is_available': true,
    'available_sizes': _sizes,
    'available_add_ons': _addOns,
  },
  {
    'id': '2',
    'name': 'Iced Latte',
    'description': 'Cold',
    'category': 'Coffee',
    'price': 6000,
    'image_url': null,
    'is_available': false,
    'available_sizes': _sizes,
    'available_add_ons': _addOns,
  },
  {
    'id': '3',
    'name': 'Water',
    'description': null,
    'category': 'Drinks',
    'price': 1000,
    'image_url': null,
    'is_available': true,
    'available_sizes': [],
    'available_add_ons': [],
  },
];