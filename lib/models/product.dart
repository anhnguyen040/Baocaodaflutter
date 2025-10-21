import 'package:flutter/material.dart';

class Product {
  final String name;
  final String image;
  final double price;
  final Color color;
  final double rating;
  final int sold;

  Product(this.name, this.image, this.price, this.color, this.rating, this.sold);
}
