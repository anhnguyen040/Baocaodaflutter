import 'package:demo_nhom7/screens/user/search_screen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/product.dart';
import '../../widgets/product_card.dart'; // Import ProductCard

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Product _productFromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Product(
      id: doc.id,
      name: data['name'] ?? 'Sản phẩm chưa đặt tên',
      imageUrl: data['image_url'] ?? data['imageUrl'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      description: data['description'] ?? '',
      stock: (data['stock'] ?? 0).toInt(),
      category: data['category'] ?? '',
      rating: (data['rating'] ?? 0).toDouble(),
      sold: (data['sold'] ?? 0).toInt(),
      color: '#FF0000',
    );
  }

  void _navigateToDetail(Product product) {
    if (mounted) {
      Navigator.pushNamed(context, '/productDetail', arguments: product);
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFFEB4D4B);

    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F7),
      appBar: AppBar(
        backgroundColor: primaryColor,
        title: const Text('VaH Cosmetics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () async {
              final snapshot = await FirebaseFirestore.instance.collection('products').get();
              final products = snapshot.docs.map((d) => _productFromSnapshot(d)).toList();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SearchScreen(products: products)),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () {
              Navigator.pushNamed(context, '/cart');
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('products').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Chưa có sản phẩm'));
          }

          final products = snapshot.data!.docs.map((d) => _productFromSnapshot(d)).toList();

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.68,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              return ProductCard(
                product: products[index],
                onTap: () => _navigateToDetail(products[index]),
              );
            },
          );
        },
      ),
    );
  }
}