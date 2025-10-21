import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'screens/login/register_screen.dart';
import 'screens/login/login_screen.dart';
import 'screens/admin/admin_dashboard.dart';
import 'screens/user/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Quan trọng: thêm dòng này để Firebase Web có config
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(VaHApp());
}

class VaHApp extends StatelessWidget {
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
      routes: {
        '/login': (context) => LoginScreen(),
        '/admin': (context) => AdminDashboard(),
        '/user': (context) => MainScreen(),
        '/register': (context) => RegisterScreen(),

      },
    );
  }
}

/// Tự động chuyển hướng dựa vào role (admin/user)
class AuthWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        if (!snapshot.hasData) return LoginScreen();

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

            if (role == 'admin') {
              return AdminDashboard();
            } else {
              return MainScreen();
            }
          },
        );

      },
    );
  }
}
