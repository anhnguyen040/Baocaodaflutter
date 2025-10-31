// lib/screens/auth/login_screen.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Cần import User
import '../../../services/auth_service.dart'; // Import AuthService
import 'register_screen.dart'; 
import 'forgot_password_screen.dart'; 

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _auth = AuthService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _signIn() async {
    setState(() => _isLoading = true);

    // Gọi hàm đăng nhập từ AuthService
    String? error = await _auth.signInWithEmail(_emailController.text, _passwordController.text);
    
    setState(() => _isLoading = false);

    if (error == null) {
      // Đăng nhập thành công, Firebase sẽ tự động điều hướng sang Wrapper/MainScreen
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đăng nhập thành công!'), backgroundColor: Colors.green),
      );
      // TẠM THỜI: Chuyển đến màn hình chính (Sau này sẽ dùng StreamBuilder)
      Navigator.pushReplacementNamed(context, '/'); 
    } else {
      // Xảy ra lỗi (Ví dụ: sai email/mật khẩu)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi Đăng nhập: $error'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color deepRose = Color(0xFFC2185B);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Icon(Icons.storefront, size: 80, color: deepRose),
              const SizedBox(height: 16),
              const Text(
                'VaH - Lipstick Shop',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: deepRose,
                ),
              ),
              const SizedBox(height: 40),

              _buildInputField(_emailController, 'Email', Icons.email_outlined, false),
              const SizedBox(height: 16),

              _buildInputField(_passwordController, 'Mật khẩu', Icons.lock_outline, true),
              const SizedBox(height: 8),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => /*const*/ ForgotPasswordScreen()));
                  },
                  child: const Text('Quên mật khẩu?', style: TextStyle(color: deepRose)),
                ),
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _isLoading ? null : _signIn,
                style: ElevatedButton.styleFrom(
                  backgroundColor: deepRose,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                child: _isLoading 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                  : const Text('Đăng nhập'),
              ),
              const SizedBox(height: 20),

              TextButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterScreen()));
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Chưa có tài khoản?', style: TextStyle(color: Colors.grey[700])),
                    const Text(' Đăng ký ngay', style: TextStyle(color: deepRose, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(
    TextEditingController controller,
    String label, 
    IconData icon, 
    bool obscureText,
  ) {
    const Color deepRose = Color(0xFFC2185B);
    return TextField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: deepRose),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Colors.grey[100],
      ),
    );
  }
}