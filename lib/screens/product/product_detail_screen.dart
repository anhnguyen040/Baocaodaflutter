// lib/screens/product/product_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Thêm: Import Provider
import '../../models/product.dart';
import '../../models/cart_provider.dart'; // Thêm: Import CartProvider
import '../../models/wishlist_provider.dart'; // Thêm: Import WishlistProvider
import 'virtual_try_on_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  // Hàm chuyển đổi tiền tệ
  String _formatCurrency(double price) {
    return price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    ) + 'đ';
  }

  @override
  Widget build(BuildContext context) {
    const Color deepRose = Color(0xFFC2185B);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết sản phẩm'),
        actions: [
          IconButton(icon: const Icon(Icons.share), onPressed: () {}),
          
          // CẬP NHẬT: Nút Giỏ hàng hiển thị số lượng sản phẩm từ CartProvider
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart_outlined), 
                    onPressed: () {
                      Navigator.pushNamed(context, '/cart'); // Điều hướng đến Giỏ hàng
                    }
                  ),
                  if (cart.items.isNotEmpty) 
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                        child: Center(
                          child: Text(
                            cart.items.length.toString(), 
                            style: TextStyle(color: deepRose, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Khu vực hình ảnh sản phẩm (Giữ nguyên giả lập)
            Container(
              height: 300,
              color: Colors.grey[100],
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.color_lens, size: 120, color: product.color),
                    const SizedBox(height: 16),
                    Container(
                      width: 100,
                      height: 12,
                      decoration: BoxDecoration(
                        color: product.color,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 20),
                      const SizedBox(width: 4),
                      Text('${product.rating}', style: const TextStyle(fontSize: 16)),
                      const SizedBox(width: 8),
                      Text('(${product.sold} đã bán)', style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Khu vực giá và khuyến mãi
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCE4EC),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Text(_formatCurrency(product.price), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: deepRose)),
                        const SizedBox(width: 8),
                        const Text('520.000đ', style: TextStyle(decoration: TextDecoration.lineThrough, color: Colors.grey)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: deepRose,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text('-15%', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Nút Thử son AR
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => VirtualTryOnScreen(product: product)),
                      );
                    },
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Thử son với AR', style: TextStyle(fontSize: 16)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: deepRose,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // CẬP NHẬT: Nút Thêm vào yêu thích (Sử dụng Consumer)
                  Consumer<WishlistProvider>(
                    builder: (context, wishlist, child) {
                      final isFav = wishlist.isFavorite(product);
                      return OutlinedButton.icon(
                        onPressed: () {
                          wishlist.toggleFavorite(product);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(isFav 
                                ? 'Đã xóa ${product.name} khỏi Yêu thích.' 
                                : 'Đã thêm ${product.name} vào Yêu thích.'
                              ),
                              backgroundColor: deepRose,
                              duration: const Duration(milliseconds: 800),
                            ),
                          );
                        },
                        icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
                        label: Text(isFav ? 'Đã thêm vào Yêu thích' : 'Thêm vào yêu thích'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: deepRose,
                          minimumSize: const Size(double.infinity, 50),
                          side: const BorderSide(color: deepRose),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      );
                    }
                  ),
                  const SizedBox(height: 24),
                  
                  // Mô tả sản phẩm
                  const Text('Mô tả sản phẩm', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(
                    'Son môi cao cấp với công thức lâu trôi, mang lại màu sắc rực rỡ và cảm giác mềm mại trên môi. Thành phần dưỡng ẩm giúp môi luôn mịn màng suốt cả ngày. Sản phẩm ${product.name} là lựa chọn hoàn hảo cho phong cách sang trọng và quyến rũ.',
                    style: TextStyle(color: Colors.grey[700], height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      // CẬP NHẬT: Truyền Context và Product vào hàm buildBottomBar
      bottomNavigationBar: _buildBottomBar(deepRose, context, product), 
    );
  }

  // CẬP NHẬT: Thêm Context và Product vào tham số
  Widget _buildBottomBar(Color deepRose, BuildContext context, Product product) {
    // Truy cập CartProvider (listen: false vì chỉ thực hiện hành động)
    final cart = Provider.of<CartProvider>(context, listen: false);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, -2))],
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              // Logic Thêm vào giỏ
              onPressed: () {
                cart.addItem(product);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Đã thêm 1 x ${product.name} vào giỏ hàng!'),
                    backgroundColor: deepRose,
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
              child: const Text('Thêm vào giỏ', style: TextStyle(fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE91E63), // Màu nhấn
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              // Logic Mua ngay (Thêm vào giỏ và chuyển màn hình)
              onPressed: () {
                cart.addItem(product);
                Navigator.pushNamed(context, '/cart'); 
              },
              child: const Text('Mua ngay', style: TextStyle(fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: deepRose,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}