// lib/screens/wrapper.dart

import 'package:demo_nhom7/screens/admin/admin_dashboard.dart';
import 'package:demo_nhom7/screens/login/login_screen.dart';
import 'package:demo_nhom7/screens/user/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../login/login_screen.dart';
import '../user/main_screen.dart';
import '../admin/admin_dashboard.dart';

class Wrapper extends StatelessWidget {
  const Wrapper({super.key});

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

        final user = snapshot.data;
        if (user != null) {
          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance.collection('users').doc(user.uid).get(),
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              if (userSnapshot.hasError ||
                  !userSnapshot.hasData ||
                  !userSnapshot.data!.exists) {
                return const Scaffold(
                  body: Center(
                    child: Text(
                      'Không thể tải thông tin người dùng. Vui lòng kiểm tra Firestore.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                );
              }

              final role = userSnapshot.data?['role'] ?? 'user';

              if (role == 'admin') {
                return const AdminDashboard();
              } else {
                return const MainScreen();
              }
            },
          );
        }

        return const LoginScreen();
      },
    );
  }
}
