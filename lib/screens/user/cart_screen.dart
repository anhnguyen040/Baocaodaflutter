import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/cart_provider.dart';
import 'order_history_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  String _formatCurrency(double price) {
    return price.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        ) +
        'đ';
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFFEE4D2D);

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
              return _buildCartItemCard(context, cartItems[index], primaryColor, cart);
            },
          );
        },
      ),
      bottomNavigationBar: Consumer<CartProvider>(
        builder: (context, cart, child) {
          if (cart.items.isEmpty) return const SizedBox.shrink();
          return _buildTotalBar(cart.totalPrice, primaryColor, context, cart);
        },
      ),
    );
  }

  Widget _buildCartItemCard(
      BuildContext context, CartItem item, Color deepRose, CartProvider cart) {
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
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: _buildProductImage(item.product.imageUrl),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.product.name,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatCurrency(item.product.price),
                    style: TextStyle(color: deepRose, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildQuantityControl(item, deepRose, cart, context),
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

  Widget _buildProductImage(String imageUrl) {
    if (imageUrl.startsWith('http')) {
      return FadeInImage.assetNetwork(
        placeholder: 'assets/images/placeholder.png',
        image: imageUrl,
        fit: BoxFit.cover,
        imageErrorBuilder: (context, error, stackTrace) =>
            const Icon(Icons.broken_image, size: 40, color: Colors.grey),
      );
    } else {
      return Image.asset(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            const Icon(Icons.broken_image, size: 40, color: Colors.grey),
      );
    }
  }

  Widget _buildQuantityControl(
      CartItem item, Color deepRose, CartProvider cart, BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => cart.updateQuantity(item, -1, context),
            child: Icon(Icons.remove, size: 20, color: deepRose),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(item.quantity.toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          GestureDetector(
            onTap: item.quantity < item.product.stock
                ? () => cart.updateQuantity(item, 1, context)
                : null,
            child: Icon(
              Icons.add,
              size: 20,
              color: item.quantity < item.product.stock ? deepRose : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalBar(double total, Color deepRose, BuildContext context, CartProvider cart) {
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
            onPressed: () async {
              await _placeOrder(cart, context);
            },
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

  Future<void> _placeOrder(CartProvider cart, BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await FirebaseFirestore.instance.collection('orders').add({
        'userId': user.uid,
        'items': cart.items
            .map((item) => {
                  'productName': item.product.name,
                  'price': item.product.price,
                  'quantity': item.quantity,
                  'picture': item.product.imageUrl, // ✅ dùng đúng key Firestore
                })
            .toList(),
        'total': cart.totalPrice,
        'status': 'Chờ xác nhận',
        'createdAt': Timestamp.now(),
      });

      cart.clearCart();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đặt hàng thành công!')),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi khi đặt hàng: $e')),
        );
      }
    }
  }
}
