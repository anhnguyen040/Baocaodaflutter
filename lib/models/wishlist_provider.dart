// lib/models/wishlist_provider.dart
import 'package:flutter/material.dart';
import 'product.dart'; // Import Product model

class WishlistProvider with ChangeNotifier {
  // Danh sách sản phẩm yêu thích
  final List<Product> _items = [];

  List<Product> get items => _items;

  // Kiểm tra xem sản phẩm đã có trong danh sách yêu thích chưa
  bool isFavorite(Product product) {
    return _items.any((item) => item.name == product.name);
  }

  // Thêm hoặc xóa sản phẩm khỏi danh sách yêu thích
  void toggleFavorite(Product product) {
    if (isFavorite(product)) {
      // Nếu đã có, thì xóa
      _items.removeWhere((item) => item.name == product.name);
    } else {
      // Nếu chưa có, thì thêm
      _items.add(product);
    }
    
    // Thông báo cho các widget nghe trạng thái
    notifyListeners();
  }
}