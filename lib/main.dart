// lib/main.dart
import 'screens/user/change_password_screen.dart';
import 'models/cart_provider.dart';
import 'models/wishlist_provider.dart';
import 'models/product.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

// Provider
import 'package:provider/provider.dart';

// Screens - Login & Admin
import 'screens/login/register_screen.dart';
import 'screens/login/login_screen.dart';
import 'screens/admin/admin_dashboard.dart';
import 'screens/admin/admin_product_screen.dart';

// Screens - User
import 'screens/user/main_screen.dart';
import 'screens/user/product_detail_screen.dart';
import 'screens/user/cart_screen.dart';
import 'screens/user/account_screen.dart';
import 'screens/user/edit_profile_screen.dart';
import 'screens/user/change_password_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
      ],
      child: const VaHApp(),
    ),
  );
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
      home: const AuthWrapper(),
      routes: {
        // 🔐 Auth routes
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),

        // 🧭 Admin routes
        '/admin': (context) => const AdminDashboard(),
        '/adminHome': (context) => const AdminDashboard(),
        '/adminProduct': (context) => const AdminProductScreen(),

        // 👩‍🦰 User routes
        '/user': (context) => const MainScreen(),
        '/account': (context) => const AccountScreen(),
        '/editProfile': (context) => const EditProfileScreen(),
        '/changePassword': (context) => const ChangePasswordScreen(),


        '/productDetail': (context) {
          final product = ModalRoute.of(context)!.settings.arguments as Product;
          return ProductDetailScreen(product: product);
        },

        '/cart': (context) => const CartScreen(),
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // 🔄 Chờ Firebase xác thực
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // ❌ Nếu chưa đăng nhập → về màn hình đăng nhập
        if (!snapshot.hasData) return const LoginScreen();

        // ✅ Nếu đã đăng nhập → kiểm tra vai trò (admin / user)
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

            if (!snap.hasData || !snap.data!.exists) {
              return const Scaffold(
                body: Center(
                    child: Text("Không tìm thấy thông tin người dùng.")),
              );
            }

            final role = snap.data!.get('role');

            // 👑 Admin vào dashboard
            if (role == 'admin') {
              return const AdminDashboard();
            }

            // 👤 Người dùng vào MainScreen
            return const MainScreen();
          },
        );
      },
    );
  }
}
