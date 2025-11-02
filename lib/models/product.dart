import 'package:flutter/material.dart';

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
  final Color color;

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
    Color? color,
  }) : color = color ?? const Color(0xFFC2185B);
}
