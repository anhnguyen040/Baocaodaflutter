import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../services/auth_service.dart';
import 'register_screen.dart'; 
import 'forgot_password_screen.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart'; 

// Import AuthWrapper để điều hướng quay lại
import '../../main.dart'; // Giả sử AuthWrapper nằm trong main.dart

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

  // ⭐️ HÀM ĐĂNG NHẬP ĐÃ SỬA LỖI ĐIỀU HƯỚNG
  void _signIn() async {
    setState(() => _isLoading = true);

    String email = _emailController.text;
    String password = _passwordController.text;

    // 1. Thực hiện đăng nhập Firebase Auth
    String? authError = await _auth.signInWithEmail(email, password);
    
    setState(() => _isLoading = false); // Tắt loading ngay lập tức

    if (authError == null) {
      // Đăng nhập thành công
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đăng nhập thành công!'), backgroundColor: Colors.green),
      );
      
      // ⭐️ SỬA ĐIỀU HƯỚNG: Xóa màn hình Login và thay thế bằng AuthWrapper.
      // AuthWrapper sẽ tự động đọc role và điều hướng đến AdminHomeScreen hoặc MainScreen.
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const AuthWrapper()),
      );

    } else {
      // Xảy ra lỗi Auth (sai mật khẩu/email)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi Đăng nhập: $authError'), backgroundColor: Colors.red),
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
                    // Cần đảm bảo route này đã được import và định nghĩa
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const ForgotPasswordScreen())); 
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