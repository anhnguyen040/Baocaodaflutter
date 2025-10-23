// lib/screens/wrapper.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'auth/login_screen.dart';
import 'main_screen.dart';

class Wrapper extends StatelessWidget {
  const Wrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // Lắng nghe Stream trạng thái người dùng từ Firebase
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Hiển thị màn hình Loading trong khi chờ kết nối Firebase
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;

        // Nếu người dùng đã đăng nhập (user không null)
        if (user != null) {
          // Chuyển đến màn hình chính
          return MainScreen();
        } 
        
        // Nếu người dùng chưa đăng nhập (user là null)
        // Chuyển đến màn hình Đăng nhập
        return const LoginScreen();
      },
    );
  }
}