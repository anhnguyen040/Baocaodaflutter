import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Cần để xử lý Timestamp nếu có

class Product {
  final String id;
  final String name;
  final String imageUrl;
  final double price;
  final String description;
  final int stock;
  final String category;
  final double rating;
  final int sold;
  final String color; // Lưu chuỗi mã màu (ví dụ: '#FF0000')

  // Constructor chính
  Product({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.description,
    required this.stock,
    required this.category,
    required this.rating,
    required this.sold,
    required this.color,
  });

  // ⭐️ GETTER MỚI: Chuyển đổi chuỗi Hex thành đối tượng Color
  Color get colorValue {
    // 1. Loại bỏ '#' nếu có
    String colorString = color.replaceAll('#', ''); 
    
    // 2. Thêm FF cho giá trị Alpha (độ mờ) nếu chỉ có 6 ký tự
    if (colorString.length == 6) {
      colorString = 'FF$colorString';
    }
    
    // 3. Chuyển đổi chuỗi Hex thành Color
    try {
      // Ví dụ: 'FFFF0000' -> Color(0xFFFF0000)
      return Color(int.parse(colorString, radix: 16));
    } catch (e) {
      // 4. Xử lý lỗi: Trả về màu xám nếu chuỗi không hợp lệ
      return Colors.grey; 
    }
  }

  // ⭐️ PHẦN ÁNH XẠ BẮT BUỘC TỪ FIRESTORE
  factory Product.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;

    // Đảm bảo dữ liệu không rỗng
    if (data == null) {
      throw StateError('Dữ liệu sản phẩm không hợp lệ hoặc không tồn tại');
    }

    // Lấy giá trị, dùng toán tử ?? để cung cấp giá trị mặc định nếu trường bị thiếu
    return Product(
      id: doc.id,
      name: data['name'] ?? 'Sản phẩm không tên',
      
      // Chuyển đổi từ num sang double, nếu không có thì mặc định là 0.0
      price: (data['price'] as num?)?.toDouble() ?? 0.0, 
      
      description: data['description'] ?? 'Không có mô tả',
      
      // Chuyển đổi từ num sang int
      stock: (data['stock'] as num?)?.toInt() ?? 0, 
      sold: (data['sold'] as num?)?.toInt() ?? 0, 

      // Các trường String/Link
      imageUrl: data['image_url'] ?? 'https://placehold.co/600x400/EE4D2D/white?text=No+Image', 
      category: data['category_id'] ?? 'Khác',
      color: data['color'] ?? '#FFFFFF', // 👈 Ánh xạ: nếu không có màu, mặc định là trắng
      
      // Rating (Chuyển đổi từ num sang double)
      rating: (data['rating'] as num?)?.toDouble() ?? 5.0, 
    );
  }
}