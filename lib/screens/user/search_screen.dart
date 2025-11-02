// lib/screens/user/search_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

// ĐÃ SỬA IMPORTS: Sử dụng đường dẫn tương đối chính xác (../../)
import '../../models/product.dart'; 
import '../../widgets/product_card.dart'; 
import 'product_detail_screen.dart'; // File nằm ngang hàng trong thư mục user/

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  
  List<Product> _allProducts = []; 
  List<Product> _searchResults = [];
  
  bool _isSearching = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchProducts();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  // Hàm chuyển đổi DocumentSnapshot thành Product Model (Lặp lại logic từ HomeScreen)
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
      color: data['color'] ?? '#FFFFFF',
    );
  }

  Future<void> _fetchProducts() async {
    try {
      final snapshot = await FirebaseFirestore.instance.collection('products').get();
      final products = snapshot.docs.map((doc) => _productFromSnapshot(doc)).toList();
      
      setState(() {
        _allProducts = products;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Lỗi tải dữ liệu: $e');
      setState(() => _isLoading = false);
    }
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _isSearching = query.isNotEmpty;
      _searchResults = _allProducts
          .where((product) =>
              product.name.toLowerCase().contains(query) ||
              product.category.toLowerCase().contains(query))
          .toList();
    });
  }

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

  String _formatCurrency(double amount) {
    final formatter = NumberFormat('#,##0', 'vi_VN');
    return formatter.format(amount);
  }
  
  @override
  Widget build(BuildContext context) {
    const deepRose = Color(0xFFEB4D4B);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: deepRose,
        title: TextField(
          controller: _searchController,
          autofocus: true,
          style: const TextStyle(color: Colors.white, fontSize: 18),
          cursorColor: Colors.white,
          decoration: InputDecoration(
            hintText: 'Tìm kiếm tên son, mã màu...',
            hintStyle: const TextStyle(color: Colors.white70),
            border: InputBorder.none,
            suffixIcon: _isSearching
                ? IconButton(
                    icon: const Icon(Icons.clear, color: Colors.white),
                    onPressed: () {
                      _searchController.clear();
                      _onSearchChanged();
                    },
                  )
                : null,
          ),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!_isSearching) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_rounded, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            const Text(
              'Nhập từ khóa để tìm kiếm sản phẩm.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.sentiment_dissatisfied, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'Không tìm thấy sản phẩm cho "${_searchController.text}".',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    // SỬ DỤNG ProductCard ĐỂ HIỂN THỊ KẾT QUẢ
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.68,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final product = _searchResults[index];
        
        // Dùng ProductCard để tái sử dụng giao diện và logic onTap
        return ProductCard(
          product: product,
          onTap: () => _navigateToDetail(product),
        );
      },
    );
  }
}