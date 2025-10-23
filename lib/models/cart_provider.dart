import 'package:flutter/material.dart';
import 'product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem(this.product, this.quantity);
}

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  void addItem(Product product) {
    final existingItem = _items.firstWhere(
      (item) => item.product.name == product.name,
      orElse: () => CartItem(product, 0), 
    );

    if (existingItem.quantity > 0) {
      existingItem.quantity += 1;
    } else {
      _items.add(CartItem(product, 1));
    }
    
    notifyListeners();
  }

  void updateQuantity(CartItem item, int change) {
    item.quantity += change;
    if (item.quantity <= 0) {
      _items.remove(item);
    }
    notifyListeners();
  }

  void removeItem(CartItem item) {
    _items.remove(item);
    notifyListeners();
  }

  double get totalPrice {
    return _items.fold(0.0, (sum, item) => sum + (item.product.price * item.quantity));
  }
}