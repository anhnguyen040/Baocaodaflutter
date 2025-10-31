// lib/models/product.dart

import 'package:flutter/material.dart';

class Product {
  // ĐÃ SỬA: Thêm các trường dữ liệu mà cả Admin và User sử dụng
  final String id;
  final String name;
  final String imageUrl; // Đổi tên từ 'image' thành 'imageUrl' (nếu cần)
  final double price;
  final String description;
  final int stock;      // Cần cho Admin
  final String category; // Cần cho Admin
  final double rating;
  final int sold;

  // Constructor đã cập nhật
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
  });
}