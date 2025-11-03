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
      (item) => item.product.id == product.id,
      orElse: () => CartItem(product, 0),
    );

    if (existingItem.quantity > 0) {
      if (existingItem.quantity < product.stock) {
        existingItem.quantity += 1;
      }
    } else {
      _items.add(CartItem(product, 1));
    }

    notifyListeners();
  }

  int get totalItemsCount {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }

  void updateQuantity(CartItem item, int change, BuildContext context) {
    item.quantity += change;

    if (item.quantity <= 0) {
      _showRemoveItemDialog(item, context);
    } else {
      if (item.quantity > item.product.stock) {
        item.quantity = item.product.stock;
      }
      notifyListeners();
    }
  }

  void _showRemoveItemDialog(CartItem item, BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận'),
        content: Text('Bạn có chắc chắn muốn xóa sản phẩm "${item.product.name}" khỏi giỏ hàng không?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              notifyListeners();
            },
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              _items.remove(item);
              notifyListeners();
              Navigator.of(ctx).pop();
            },
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  void removeItem(CartItem item) {
    _items.remove(item);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  double get totalPrice {
    return _items.fold(0.0, (sum, item) => sum + (item.product.price * item.quantity));
  }
}
