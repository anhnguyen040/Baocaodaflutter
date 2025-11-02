import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../widgets/product_card.dart';

class SearchScreen extends StatefulWidget {
  final List<Product> products;

  const SearchScreen({super.key, required this.products});

  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Product> _searchResults = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  // // Hàm chuyển đổi DocumentSnapshot thành Product Model (Lặp lại logic từ HomeScreen)
  // Product _productFromSnapshot(DocumentSnapshot doc) {
  //   final data = doc.data() as Map<String, dynamic>;
  //   return Product(
  //     id: doc.id,
  //     name: data['name'] ?? 'Sản phẩm chưa đặt tên',
  //     imageUrl: data['image_url'] ?? data['imageUrl'] ?? '', 
  //     price: (data['price'] ?? 0).toDouble(),
  //     description: data['description'] ?? '',
  //     stock: (data['stock'] ?? 0).toInt(),
  //     category: data['category'] ?? '',
  //     rating: (data['rating'] ?? 0).toDouble(),
  //     sold: (data['sold'] ?? 0).toInt(),
  //     color: data['color'] ?? '#FFFFFF',
  //   );
  // }

  // Future<void> _fetchProducts() async {
  //   try {
  //     final snapshot = await FirebaseFirestore.instance.collection('products').get();
  //     final products = snapshot.docs.map((doc) => _productFromSnapshot(doc)).toList();
      
  //     setState(() {
  //       _allProducts = products;
  //       _isLoading = false;
  //     });
  //   } catch (e) {
  //     debugPrint('Lỗi tải dữ liệu: $e');
  //     setState(() => _isLoading = false);
  //   }
  // }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _isSearching = query.isNotEmpty;
      if (query.isEmpty) {
        _searchResults = [];
      } else {
        _searchResults = widget.products.where(
          (product) => product.name.toLowerCase().contains(query),
        ).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Tìm kiếm tên son...',
            border: InputBorder.none,
          ),
        ),
      ),
      body: _searchResults.isEmpty && !_isSearching
          ? const Center(child: Text('Nhập từ khóa để tìm sản phẩm'))
          : GridView.builder(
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
            ),
    );
  }
}