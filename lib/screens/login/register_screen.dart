// lib/screens/auth/register_screen.dart

import 'package:flutter/material.dart';
import '../../../services/auth_service.dart'; // Import AuthService

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthService _auth = AuthService();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _register() async {
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mật khẩu xác nhận không khớp.'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);
    
    // Gọi hàm đăng ký từ AuthService
    String? error = await _auth.registerWithEmail(_emailController.text, _passwordController.text);
    
    setState(() => _isLoading = false);

    if (error == null) {
      // Đăng ký thành công
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đăng ký thành công! Đang chuyển đến Đăng nhập...'), backgroundColor: Colors.green),
      );
      Navigator.pop(context); // Quay lại màn hình đăng nhập
    } else {
      // Xảy ra lỗi (Ví dụ: email đã được sử dụng, mật khẩu quá yếu)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: $error'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color deepRose = Color(0xFFC2185B);
    return Scaffold(
      appBar: AppBar(title: const Text('Đăng ký tài khoản')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _buildInputField(_nameController, 'Họ và Tên', Icons.person_outline, false),
            const SizedBox(height: 16),
            _buildInputField(_emailController, 'Email', Icons.email_outlined, false, keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 16),
            _buildInputField(_phoneController, 'Số điện thoại', Icons.phone_outlined, false, keyboardType: TextInputType.phone),
            const SizedBox(height: 16),
            _buildInputField(_passwordController, 'Mật khẩu', Icons.lock_outline, true),
            const SizedBox(height: 16),
            _buildInputField(_confirmPasswordController, 'Xác nhận Mật khẩu', Icons.lock_reset_outlined, true),
            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: _isLoading ? null : _register, // Vô hiệu hóa nút khi đang tải
              style: ElevatedButton.styleFrom(
                backgroundColor: deepRose,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              child: _isLoading 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                : const Text('Đăng ký'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(
    TextEditingController controller,
    String label, 
    IconData icon, 
    bool obscureText, 
    {TextInputType keyboardType = TextInputType.text}
  ) {
    const Color deepRose = Color(0xFFC2185B);
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: deepRose),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Colors.grey[100],
      ),
    );
  }
}