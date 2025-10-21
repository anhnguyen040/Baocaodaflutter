import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';



// --- PHẦN 1: WIDGET ĐIỀU HƯỚNG CHÍNH (MAINSCREEN) ---

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // Danh sách các màn hình con
  final List<Widget> _screens = [
    const HomeScreen(), // Tab 0: Trang chủ (Hiển thị danh sách sản phẩm)
    const PlaceholderScreen(title: 'Yêu thích'), // Tab 1
    const PlaceholderScreen(title: 'Thông báo'), // Tab 2
    const PlaceholderScreen(title: 'Đơn hàng'), // Tab 3
    const PlaceholderScreen(title: 'Tài khoản'), // Tab 4
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFFEE4D2D),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Yêu thích'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications_none), label: 'Thông báo'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Đơn hàng'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Tài khoản'),
        ],
      ),
    );
  }
}

// --- PHẦN 2: MÀN HÌNH CHÍNH (HOMESCREEN - DANH SÁCH SẢN PHẨM) ---

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trang chủ'),
        backgroundColor: const Color(0xFFEE4D2D),
        automaticallyImplyLeading: false, // Ẩn nút back
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('products').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi tải dữ liệu: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Chưa có sản phẩm nào.'));
          }

          final products = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final productData = products[index].data() as Map<String, dynamic>;
              
              // Lấy dữ liệu an toàn
              final name = productData['name'] ?? 'Không tên';
              final price = (productData['price'] as num?)?.toDouble() ?? 0.0;
              final imageUrl = productData['image_url'] ?? '';
              final rating = (productData['rating'] as num?)?.toDouble() ?? 0.0;
              final description = productData['description'] ?? 'Không có mô tả.';

              return ProductCard(
                name: name,
                price: price,
                imageUrl: imageUrl,
                rating: rating,
                description: description,
              );
            },
          );
        },
      ),
    );
  }
}

// --- PHẦN 3: WIDGET HIỂN THỊ THẺ SẢN PHẨM (PRODUCT CARD) ---

class ProductCard extends StatelessWidget {
  final String name;
  final double price;
  final String imageUrl;
  final double rating;
  final String description;

  const ProductCard({
    super.key,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.rating,
    required this.description,
  });

  String _formatCurrency(double amount) {
    final formatter = NumberFormat('#,##0', 'vi_VN');
    return formatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final shortUrl = imageUrl.length > 50 ? '${imageUrl.substring(0, 47)}...' : imageUrl;
    final formattedPrice = _formatCurrency(price);
    
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: InkWell(
        onTap: () {
          // TODO: Thêm logic điều hướng đến trang chi tiết sản phẩm
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Xem chi tiết sản phẩm: $name')),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Khu vực Hình ảnh (Sử dụng Image.network)
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey[200],
                ),
                clipBehavior: Clip.antiAlias,
                child: imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              color: const Color(0xFFEE4D2D),
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          // HIỂN THỊ LỖI VÀ URL ĐỂ GỠ LỖI CÁC VẤN ĐỀ VỀ LINK
                          print('Image load error: $error for URL: $imageUrl');
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.broken_image, color: Colors.red, size: 30),
                                const SizedBox(height: 4),
                                Text(
                                  shortUrl, 
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 8, color: Colors.red),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          );
                        },
                      )
                    : const Center(
                        child: Icon(Icons.image_not_supported, color: Colors.grey, size: 40),
                      ),
              ),
              const SizedBox(width: 16),
              
              // 2. Khu vực Thông tin
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    // Rating
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          rating.toStringAsFixed(1),
                          style: const TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Price
                    Text(
                      '$formattedPrice VNĐ',
                      style: const TextStyle(
                        color: Color(0xFFEE4D2D),
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Description
                    Text(
                      description,
                      style: const TextStyle(fontSize: 12, color: Colors.black54),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- PHẦN 4: WIDGET DỰ PHÒNG (PLACEHOLDER) ---

class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: const Color(0xFFEE4D2D),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Text('Màn hình "$title" đang được phát triển.',
            style: const TextStyle(fontSize: 18, color: Colors.grey)),
      ),
    );
  }
}
