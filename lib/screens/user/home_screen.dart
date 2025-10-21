import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/product.dart';
import '../../widgets/product_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  /// Hàm chuyển DocumentSnapshot Firestore thành model Product
  Product _productFromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Product(
      data['name'] ?? 'Sản phẩm chưa đặt tên',
      data['image'] ?? '',
      (data['price'] ?? 0).toDouble(),
      Colors.redAccent,
      (data['rating'] ?? 0).toDouble(),
      (data['sold'] ?? 0).toInt(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sản phẩm nổi bật'),
        centerTitle: true,
        backgroundColor: const Color(0xFFEE4D2D),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('products').snapshots(),
        builder: (context, snapshot) {
          // Kiểm tra trạng thái kết nối
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Kiểm tra lỗi
          if (snapshot.hasError) {
            return const Center(child: Text('Lỗi tải dữ liệu sản phẩm'));
          }

          // Kiểm tra dữ liệu trống
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Chưa có sản phẩm nào'));
          }

          // Chuyển dữ liệu Firestore → danh sách Product
          final products = snapshot.data!.docs.map((doc) => _productFromSnapshot(doc)).toList();

          // Hiển thị danh sách sản phẩm
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.7,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              return ProductCard(
                product: products[index],
                onTap: () {
                  // Điều hướng sang trang chi tiết sản phẩm
                  Navigator.pushNamed(
                    context,
                    '/productDetail',
                    arguments: products[index],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
