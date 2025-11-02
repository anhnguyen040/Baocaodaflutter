// lib/main.dart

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

// Screens
import 'screens/login/register_screen.dart';
import 'screens/login/login_screen.dart';
import 'screens/admin/admin_dashboard.dart';
import 'screens/admin/admin_product_screen.dart';
import 'screens/user/main_screen.dart';
import 'screens/user/product_detail_screen.dart';
import 'screens/user/cart_screen.dart'; // ✅ THÊM IMPORT CART SCREEN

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
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),

        // 👇 Thêm route admin mới
        '/admin': (context) => const AdminDashboard(),
        '/adminHome': (context) => const AdminDashboard(),
        '/adminProduct': (context) => const AdminProductScreen(),
        '/user': (context) => const MainScreen(),
        '/productDetail': (context) {
          final product = ModalRoute.of(context)!.settings.arguments as Product;
          return ProductDetailScreen(product: product);
        },
        
        // ✅ FIX ROUTE: Thêm route CartScreen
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
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (!snapshot.hasData) return const LoginScreen();

        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('users')
              .doc(snapshot.data!.uid)
              .get(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            }
            if (!snap.hasData || !snap.data!.exists) {
              return const Scaffold(
                body: Center(child: Text("Không tìm thấy thông tin người dùng.")),
              );
            }

            final role = snap.data!.get('role');
            if (role == 'admin') {
              return const AdminDashboard(); // 👉 Admin vào dashboard
            } else {
              return const MainScreen();
            }
          },
        );
      },
    );
  }
}
