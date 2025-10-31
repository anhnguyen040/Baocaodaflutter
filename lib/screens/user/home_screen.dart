import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/product.dart';
import '../product/product_detail_screen.dart'; // Đảm bảo đúng đường dẫn
import '../../widgets/product_card.dart'; // Import ProductCard

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String searchQuery = '';

  // Hàm chuyển đổi DocumentSnapshot từ Firestore sang Product Model
  Product _productFromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Product(
      id: doc.id,
      name: data['name'] ?? 'Sản phẩm chưa đặt tên',
      imageUrl: data['image_url'] ?? data['imageUrl'] ?? '', // Dùng image_url hoặc imageUrl
      price: (data['price'] ?? 0).toDouble(),
      description: data['description'] ?? '',
      stock: (data['stock'] ?? 0).toInt(),
      category: data['category'] ?? '',
      rating: (data['rating'] ?? 0).toDouble(),
      sold: (data['sold'] ?? 0).toInt(),
    );
  }

  // HÀM ĐIỀU HƯỚNG CHÍNH
  void _navigateToDetail(Product product) {
    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProductDetailScreen(product: product),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEB4D4B),
        centerTitle: true,
        elevation: 0,
        title: const Text(
          'Sản phẩm nổi bật',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        // Nút tìm kiếm (Điều hướng đến SearchScreen)
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {
              // CẦN SỬ DỤNG MaterialPageRoute HOẶC route NAMED nếu bạn có route /search
              // Để đơn giản, ta dùng AppBar hiện tại để hiển thị tiêu đề và chỉ điều hướng nếu cần
              // Logic tìm kiếm chính sẽ thực hiện trong TextField bên dưới
            },
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
            onPressed: () {
              // TODO: Điều hướng đến CartScreen
            },
          ),
        ],
      ),

      body: Column(
        children: [
          // Thanh tìm kiếm (Inline Search - Filter)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: TextField(
              onChanged: (value) {
                // Tự động lọc khi người dùng gõ
                setState(() {
                  searchQuery = value.toLowerCase().trim();
                });
              },
              decoration: const InputDecoration(
                hintText: 'Tìm kiếm sản phẩm...',
                border: InputBorder.none,
                icon: Icon(Icons.search, color: Color(0xFFEB4D4B)),
              ),
            ),
          ),

          // Danh sách sản phẩm (Lấy từ Firestore)
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('products').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator(color: Color(0xFFEB4D4B)));
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Lỗi tải dữ liệu sản phẩm: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('Chưa có sản phẩm nào'));
                }

                // Lọc sản phẩm theo ô tìm kiếm (searchQuery)
                final products = snapshot.data!.docs
                    .map((doc) => _productFromSnapshot(doc))
                    .where((product) =>
                        product.name.toLowerCase().contains(searchQuery))
                    .toList();

                if (products.isEmpty) {
                  return const Center(child: Text('Không tìm thấy sản phẩm phù hợp'));
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.68,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    
                    // SỬA LỖI: TRUYỀN HÀM ĐIỀU HƯỚNG VÀO PRODUCT CARD
                    return ProductCard(
                      product: product,
                      onTap: () => _navigateToDetail(product), 
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}