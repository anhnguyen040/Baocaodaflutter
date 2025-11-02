import 'package:flutter/material.dart';
import '../../../models/product.dart';
import 'package:provider/provider.dart';
import '../../models/cart_provider.dart';
import '../../models/wishlist_provider.dart';
import 'virtual_try_on_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  String _formatCurrency(double price) {
    return price.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        ) +
        'đ';
  }

  @override
  Widget build(BuildContext context) {
    const Color deepRose = Color(0xFFC2185B);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết sản phẩm'),
        actions: [
          IconButton(icon: const Icon(Icons.share), onPressed: () {}),
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Stack(
                children: [
                  IconButton(
                      icon: const Icon(Icons.shopping_cart_outlined),
                      onPressed: () {
                        Navigator.pushNamed(context, '/cart');
                      }),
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
                            cart.totalItemsCount.toString(),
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
            product.imageUrl.startsWith('http')
                ? Image.network(product.imageUrl, width: double.infinity, height: 300, fit: BoxFit.cover)
                : Image.asset(product.imageUrl, width: double.infinity, height: 300, fit: BoxFit.cover),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(product.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(children: [
                  const Icon(Icons.star, color: Colors.amber, size: 20),
                  const SizedBox(width: 6),
                  Text(product.rating.toStringAsFixed(1), style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 12),
                  Text('Đã bán ${product.sold}', style: const TextStyle(color: Colors.grey)),
                ]),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFFCE4EC), borderRadius: BorderRadius.circular(8)),
                  child: Row(children: [
                    Text(_formatCurrency(product.price), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: deepRose)),
                    const SizedBox(width: 8),
                    const Text('520.000đ', style: TextStyle(decoration: TextDecoration.lineThrough, color: Colors.grey)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: deepRose, borderRadius: BorderRadius.circular(4)),
                      child: const Text('-15%', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ]),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => VirtualTryOnScreen(product: product)));
                  },
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Thử son với AR'),
                  style: ElevatedButton.styleFrom(backgroundColor: deepRose, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 48)),
                ),
                const SizedBox(height: 12),
                Consumer<WishlistProvider>(builder: (context, wishlist, child) {
                  final isFav = wishlist.isFavorite(product);
                  return OutlinedButton.icon(
                    onPressed: () {
                      wishlist.toggleFavorite(product);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isFav ? 'Đã xóa ${product.name} khỏi Yêu thích.' : 'Đã thêm ${product.name} vào Yêu thích.'), backgroundColor: deepRose));
                    },
                    icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
                    label: Text(isFav ? 'Đã thêm vào Yêu thích' : 'Thêm vào yêu thích'),
                    style: OutlinedButton.styleFrom(foregroundColor: deepRose, minimumSize: const Size(double.infinity, 48), side: const BorderSide(color: deepRose)),
                  );
                }),
                const SizedBox(height: 16),
                const Text('Mô tả sản phẩm', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(product.description, style: TextStyle(color: Colors.grey[700], height: 1.5)),
              ]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(deepRose, context, product),
    );
  }

  Widget _buildBottomBar(Color deepRose, BuildContext context, Product product) {
    final cart = Provider.of<CartProvider>(context, listen: false);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(color: Colors.white),
      child: Row(children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              cart.addItem(product);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Đã thêm 1 x ${product.name} vào giỏ hàng!'), backgroundColor: deepRose));
            },
            child: const Text('Thêm vào giỏ'),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE91E63)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              cart.addItem(product);
              Navigator.pushNamed(context, '/cart');
            },
            child: const Text('Mua ngay'),
            style: ElevatedButton.styleFrom(backgroundColor: deepRose),
          ),
        ),
      ]),
    );
  }
}
