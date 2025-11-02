// lib/screens/main_screen.dart
import 'package:flutter/material.dart';
import 'home_screen.dart'; // Sẽ tạo trong bước tiếp theo
import 'wishlist_screen.dart'; // Sẽ tạo sau
import 'notification_screen.dart'; // Sẽ tạo sau
import 'order_history_screen.dart'; // Sẽ tạo sau
import 'account_screen.dart'; // Sẽ tạo sau

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  
  // Danh sách các màn hình tương ứng với các tab
  final List<Widget> _screens = [
    // Trang chủ
    HomeScreen(), 
    // Yêu thích
    WishlistScreen(), 
    // Thông báo
    NotificationScreen(), 
    // Đơn hàng
    OrderHistoryScreen(), 
    // Tài khoản
    AccountScreen(), 
  ];

  @override
  Widget build(BuildContext context) {
    // Màu Deep Rose được định nghĩa trong main.dart
    const Color deepRose = Color(0xFFC2185B); 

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
        selectedItemColor: deepRose,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Yêu thích'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications_none), label: 'Thông báo'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Đơn hàng'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Tài khoản'),
        ],
      ),
    );
  }
}