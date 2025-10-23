// lib/services/auth_service.dart

import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream trạng thái người dùng (null nếu chưa đăng nhập)
  Stream<User?> get user {
    return _auth.authStateChanges();
  }

  // Đăng ký bằng Email và Mật khẩu
  Future<String?> registerWithEmail(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(email: email, password: password);
      return null; // Đăng ký thành công
    } on FirebaseAuthException catch (e) {
      return e.message; // Trả về thông báo lỗi cụ thể
    } catch (e) {
      return e.toString();
    }
  }

  // Đăng nhập bằng Email và Mật khẩu
  Future<String?> signInWithEmail(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null; // Đăng nhập thành công
    } on FirebaseAuthException catch (e) {
      return e.message; // Trả về thông báo lỗi cụ thể
    } catch (e) {
      return e.toString();
    }
  }

  // Quên mật khẩu (Gửi email reset)
  Future<String?> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null; // Gửi thành công
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  // Đăng xuất
  Future<void> signOut() async {
    await _auth.signOut();
  }
}