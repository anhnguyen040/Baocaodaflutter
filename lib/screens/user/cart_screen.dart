import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/cart_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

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
      appBar: AppBar(title: const Text('Giỏ hàng của tôi')),

      body: Consumer<CartProvider>(
        builder: (context, cart, child) {
          final cartItems = cart.items;

          if (cartItems.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text('Giỏ hàng trống!', style: TextStyle(fontSize: 18, color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: cartItems.length,
            itemBuilder: (context, index) {
              final item = cartItems[index];
              return _buildCartItemCard(context, item, deepRose, cart);
            },
          );
        },
      ),

      // ✅ SỬA LỖI: Luôn trả về Widget, không được trả null
      bottomNavigationBar: Consumer<CartProvider>(
        builder: (context, cart, child) {
          if (cart.items.isEmpty) {
            return const SizedBox.shrink(); // Widget rỗng
          }
          return _buildTotalBar(cart.totalPrice, deepRose, context);
        },
      ),
    );
  }

  Widget _buildCartItemCard(BuildContext context, CartItem item, Color deepRose, CartProvider cart) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  item.product.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.image_not_supported, size: 40, color: Colors.grey);
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.product.name,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(
                    _formatCurrency(item.product.price),
                    style: TextStyle(color: deepRose, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildQuantityControl(item, deepRose, cart),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () => cart.removeItem(item),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuantityControl(CartItem item, Color deepRose, CartProvider cart) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _buildQuantityButton(Icons.remove, deepRose, () => cart.updateQuantity(item, -1)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(item.quantity.toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          _buildQuantityButton(Icons.add, deepRose, () => cart.updateQuantity(item, 1)),
        ],
      ),
    );
  }

  Widget _buildQuantityButton(IconData icon, Color deepRose, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(icon, size: 20, color: deepRose),
    );
  }

  Widget _buildTotalBar(double total, Color deepRose, BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: const Offset(0, -2))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Tổng cộng:', style: TextStyle(fontSize: 16)),
              Text(
                _formatCurrency(total),
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: deepRose),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: deepRose,
              foregroundColor: Colors.white,
              minimumSize: Size(MediaQuery.of(context).size.width, 55),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Tiến hành thanh toán', style: TextStyle(fontSize: 18)),
          ),
        ],
      ),
    );
  }
}
