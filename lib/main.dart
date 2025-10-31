// lib/main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

// Import các màn hình
import 'screens/login/register_screen.dart';
import 'screens/login/login_screen.dart';
import 'screens/admin/admin_dashboard.dart';
import 'screens/admin/admin_home_screen.dart';
import 'screens/admin/admin_product_screen.dart';
import 'screens/user/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Khởi tạo Firebase (bắt buộc cho web)
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(VaHApp());
}

class VaHApp extends StatelessWidget {
  const VaHApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VaH - Lipstick Shop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFFEE4D2D),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFEE4D2D),
          elevation: 0,
        ),
      ),
      home: AuthWrapper(),

      // ✅ Các route trong toàn bộ app
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),

        // 👇 Thêm route admin mới
        '/admin': (context) => const AdminDashboard(),
        '/adminHome': (context) => const AdminHomeScreen(),
        '/adminProduct': (context) => const AdminProductScreen(),

        // 👇 Route cho user
        '/user': (context) => const MainScreen(),
      },
    );
  }
}

/// ✅ Tự động chuyển hướng dựa theo trạng thái đăng nhập & role
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Nếu chưa đăng nhập -> quay về Login
        if (!snapshot.hasData) return const LoginScreen();

        // Nếu có user -> kiểm tra role
        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('users')
              .doc(snapshot.data!.uid)
              .get(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (snap.hasError) {
              print("🔥 Lỗi Firestore: ${snap.error}");
              return const Scaffold(
                body: Center(child: Text("Lỗi khi tải thông tin người dùng.")),
              );
            }

            if (!snap.hasData || !snap.data!.exists) {
              print("⚠️ Không có dữ liệu user: ${snapshot.data!.uid}");
              return const Scaffold(
                body: Center(child: Text("Không tìm thấy thông tin người dùng.")),
              );
            }

            final role = snap.data!.get('role');
            print("✅ UID: ${snapshot.data!.uid} | ROLE: $role");

            // ✅ Điều hướng theo quyền
            if (role == 'admin') {
              return const AdminHomeScreen(); // 👉 Admin vào dashboard
            } else {
              return const MainScreen(); // 👉 User vào trang chính
            }
          },
        );
      },
    );
  }
}
