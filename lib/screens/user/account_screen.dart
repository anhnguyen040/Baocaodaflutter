import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  void _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F7),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header hiển thị thông tin người dùng
            Container(
              width: double.infinity,
              height: 200,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFEE4D2D), Color(0xFFF97B52)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(24)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 45,
                    backgroundColor: Colors.white,
                    child: Text(
                      user?.email?.substring(0, 1).toUpperCase() ?? 'U',
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFEE4D2D),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    user?.email ?? 'Người dùng chưa đăng nhập',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Danh sách các chức năng tài khoản
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 3,
              child: Column(
                children: [
                  // Chỉnh sửa thông tin
                  ListTile(
                    leading: const Icon(Icons.person_outline,
                        color: Color(0xFFEE4D2D)),
                    title: const Text('Chỉnh sửa thông tin cá nhân'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.pushNamed(context, '/editProfile');
                    },
                  ),
                  const Divider(height: 1),

                  // Đổi mật khẩu
                  ListTile(
                    leading: const Icon(Icons.lock_outline,
                        color: Color(0xFFEE4D2D)),
                    title: const Text('Đổi mật khẩu'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.pushNamed(context, '/changePassword');
                    },
                  ),
                  const Divider(height: 1),

                  // Lịch sử đơn hàng
                  ListTile(
                    leading:
                        const Icon(Icons.history, color: Color(0xFFEE4D2D)),
                    title: const Text('Lịch sử đơn hàng'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      // TODO: Mở màn hình lịch sử đơn hàng (sẽ làm sau)
                    },
                  ),
                  const Divider(height: 1),

                  // Trung tâm trợ giúp
                  ListTile(
                    leading:
                        const Icon(Icons.help_outline, color: Color(0xFFEE4D2D)),
                    title: const Text('Trung tâm trợ giúp'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      // TODO: Mở màn hình hỗ trợ (sẽ thêm sau)
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Nút đăng xuất
            ElevatedButton.icon(
              onPressed: () => _logout(context),
              icon: const Icon(Icons.logout),
              label: const Text('Đăng xuất'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEE4D2D),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
