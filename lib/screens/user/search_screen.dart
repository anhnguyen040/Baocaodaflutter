// lib/screens/search_screen.dart
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../widgets/product_card.dart'; // Import ProductCard để hiển thị kết quả

class SearchScreen extends StatefulWidget {
  final List<Product> products; // Danh sách sản phẩm để tìm kiếm

  const SearchScreen({super.key, required this.products});

  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Product> _searchResults = [];
  bool _isSearching = false;
  final Color deepRose = Color(0xFFC2185B);

  @override
  void initState() {
    super.initState();
    // Bắt đầu lắng nghe sự thay đổi của thanh tìm kiếm
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  // Logic tìm kiếm sản phẩm
  void _onSearchChanged() {
    String query = _searchController.text.toLowerCase();
    setState(() {
      _isSearching = query.isNotEmpty;
      if (query.isEmpty) {
        _searchResults = [];
      } else {
        // Lọc sản phẩm theo Tên sản phẩm
        _searchResults = widget.products.where((product) {
          return product.name.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Thanh tìm kiếm ngay trong AppBar
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Tìm kiếm tên son, mã màu...',
            hintStyle: const TextStyle(color: Colors.white70),
            border: InputBorder.none,
            suffixIcon: _isSearching
                ? IconButton(
                    icon: const Icon(Icons.clear, color: Colors.white),
                    onPressed: () {
                      _searchController.clear();
                      _onSearchChanged(); // Cập nhật lại kết quả
                    },
                  )
                : null,
          ),
          style: const TextStyle(color: Colors.white, fontSize: 18),
          cursorColor: Colors.white,
        ),
        actions: [
          // Nút Giỏ hàng (giữ lại trên màn hình tìm kiếm cho tiện)
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () {
              // TODO: Điều hướng đến CartScreen
            },
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (!_isSearching) {
      // Khi chưa tìm kiếm
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_rounded, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            const Text('Nhập từ khóa để tìm kiếm sản phẩm.', style: TextStyle(fontSize: 16, color: Colors.grey)),
          ],
        ),
      );
    } 
    
    if (_searchResults.isEmpty) {
      // Không có kết quả
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.sentiment_dissatisfied, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text('Không tìm thấy sản phẩm cho "${_searchController.text}".', style: const TextStyle(fontSize: 16, color: Colors.grey), textAlign: TextAlign.center),
          ],
        ),
      );
    } 
    
    // Hiển thị kết quả dưới dạng GridView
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
        return ProductCard(product: _searchResults[index]);
      },
    );
  }
}