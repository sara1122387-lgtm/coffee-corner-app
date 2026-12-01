import 'package:flutter/foundation.dart';

import '../../../shared/models/cart_item.dart';

class CartManager extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get itemCount {
    return _items.fold(0, (total, item) => total + item.quantity);
  }

  int get totalPrice {
    return _items.fold(0, (total, item) => total + item.totalPrice);
  }

  void addItem(CartItem newItem) {
    final existingIndex = _items.indexWhere(
      (item) => item.hasSameConfiguration(newItem),
    );

    if (existingIndex == -1) {
      _items.add(newItem);
    } else {
      final existingItem = _items[existingIndex];

      _items[existingIndex] = existingItem.copyWith(
        quantity: existingItem.quantity + newItem.quantity,
      );
    }

    notifyListeners();
  }

  void updateQuantity(int index, int quantity) {
    _validateIndex(index);

    if (quantity < 1) {
      throw ArgumentError.value(
        quantity,
        'quantity',
        'Quantity must be at least 1.',
      );
    }

    _items[index] = _items[index].copyWith(quantity: quantity);
    notifyListeners();
  }

  void removeItemAt(int index) {
    _validateIndex(index);

    _items.removeAt(index);
    notifyListeners();
  }

  void clear() {
    if (_items.isEmpty) return;

    _items.clear();
    notifyListeners();
  }

  void _validateIndex(int index) {
    if (index < 0 || index >= _items.length) {
      throw RangeError.index(index, _items, 'index');
    }
  }
}
