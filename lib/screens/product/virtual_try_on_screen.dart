// lib/screens/product/virtual_try_on_screen.dart
import 'package:flutter/material.dart';
import '../../../models/product.dart';

class VirtualTryOnScreen extends StatefulWidget {
  final Product product;

  const VirtualTryOnScreen({super.key, required this.product});

  @override
  _VirtualTryOnScreenState createState() => _VirtualTryOnScreenState();
}

class _VirtualTryOnScreenState extends State<VirtualTryOnScreen> {
  // Trạng thái giả lập phát hiện khuôn mặt
  bool _faceDetected = false; 

  @override
  Widget build(BuildContext context) {
    const Color deepRose = Color(0xFFC2185B);
    
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        // AppBar trong suốt để camera nhìn đẹp hơn
        backgroundColor: Colors.transparent, 
        elevation: 0,
        title: const Text('Thử son AR', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      extendBodyBehindAppBar: true, // Kéo dài body ra sau AppBar
      body: Stack(
        children: [
          // Khu vực Camera Preview (Mock)
          Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.grey[900],
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 250,
                    height: 350,
                    decoration: BoxDecoration(
                      border: Border.all(color: _faceDetected ? Colors.green : Colors.white, width: 3),
                      borderRadius: BorderRadius.circular(125), // Khung hình bầu dục
                    ),
                    child: Center(
                      child: Icon(Icons.face, size: 100, color: Colors.white54),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Hướng dẫn nếu chưa phát hiện khuôn mặt
                  if (!_faceDetected)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Text(
                        'Vui lòng đưa khuôn mặt vào khung',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Lớp phủ màu son (Mock)
          if (_faceDetected)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 100), // Dịch chuyển lên để giả lập vị trí môi
                  // Mock lips với màu son đã chọn
                  Container(
                    width: 80,
                    height: 30,
                    decoration: BoxDecoration(
                      color: widget.product.color.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(color: widget.product.color.withOpacity(0.5), blurRadius: 10),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // Thanh điều khiển dưới cùng
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                // Gradient mờ dần từ dưới lên
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black87, Colors.transparent],
                ),
              ),
              child: Column(
                children: [
                  // Thông tin son đang thử
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: widget.product.color,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: const SizedBox(width: 30, height: 30),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        widget.product.name,
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Các nút chức năng
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildButton(Icons.camera_alt, 'Chụp ảnh', () {}),
                      // Nút giả lập phát hiện khuôn mặt để xem hiệu ứng
                      _buildButton(Icons.face, _faceDetected ? 'Đã phát hiện' : 'Phát hiện', () {
                        setState(() {
                          _faceDetected = !_faceDetected;
                        });
                      }),
                      _buildButton(Icons.shopping_cart, 'Mua ngay', () {
                        // TODO: Điều hướng đến ProductDetailScreen hoặc thêm vào giỏ
                        Navigator.pop(context); 
                      }),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Colors.white24,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
    );
  }
}