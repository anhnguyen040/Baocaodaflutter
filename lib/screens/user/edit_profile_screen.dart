import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late User user;
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    user = FirebaseAuth.instance.currentUser!;
      _emailController.text = user.email ?? '';
      _nameController.text = user.displayName ?? '';

  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _updateProfile() async {
    if (!mounted) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      user = FirebaseAuth.instance.currentUser!;
      if (user == null) throw FirebaseAuthException(code: 'no-current-user', message: 'Người dùng chưa đăng nhập');

      // Cập nhật displayName trước (không cần reauth)
      if (_nameController.text.trim() != (user!.displayName ?? '')) {
        await user!.updateDisplayName(_nameController.text.trim());
      }

      // Nếu email thay đổi -> cần xử lý updateEmail (có thể yêu cầu reauth)
      final newEmail = _emailController.text.trim();
      if (newEmail.isNotEmpty && newEmail != (user!.email ?? '')) {
        try {
        await user.verifyBeforeUpdateEmail(newEmail);

        } on FirebaseAuthException catch (e) {
          if (e.code == 'requires-recent-login') {
            // Yêu cầu xác thực lại
            final ok = await _showReauthenticateDialog();
            if (ok == true) {
              // Sau khi reauth, thử lại updateEmail
              user = FirebaseAuth.instance.currentUser!;
          await user.verifyBeforeUpdateEmail(newEmail);

            } else {
              throw FirebaseAuthException(code: 'reauth-cancelled', message: 'Người dùng hủy xác thực lại');
            }
          } else {
            rethrow;
          }
        }
      }

      // reload để cập nhật thông tin user phía client
      await FirebaseAuth.instance.currentUser?.reload();
      user = FirebaseAuth.instance.currentUser!;

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cập nhật thông tin thành công')),
      );
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: ${e.message} (code: ${e.code})')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Có lỗi: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Hiển thị dialog yêu cầu nhập lại mật khẩu để reauthenticate.
  /// Trả về true nếu reauth thành công, false nếu hủy hoặc thất bại.
  Future<bool?> _showReauthenticateDialog() async {
    final passwordController = TextEditingController();
    bool inProgress = false;
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Xác thực lại'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Vì lý do an toàn, vui lòng nhập lại mật khẩu hiện tại để thay đổi email.'),
                const SizedBox(height: 12),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Mật khẩu hiện tại',
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: inProgress
                    ? null
                    : () {
                        Navigator.of(context).pop(false);
                      },
                child: const Text('Hủy'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEE4D2D)),
                onPressed: inProgress
                    ? null
                    : () async {
                        final pwd = passwordController.text;
                        if (pwd.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Vui lòng nhập mật khẩu')),
                          );
                          return;
                        }
                        setStateDialog(() => inProgress = true);
                        try {
                          final currentUser = FirebaseAuth.instance.currentUser;
                          if (currentUser == null) throw FirebaseAuthException(code: 'no-current-user', message: 'Người dùng chưa đăng nhập');

                          final credential = EmailAuthProvider.credential(email: currentUser.email ?? '', password: pwd);
                          await currentUser.reauthenticateWithCredential(credential);

                          // reauth thành công
                          Navigator.of(context).pop(true);
                        } on FirebaseAuthException catch (e) {
                          setStateDialog(() => inProgress = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Xác thực thất bại: ${e.message}')),
                          );
                        } catch (e) {
                          setStateDialog(() => inProgress = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Lỗi khi xác thực: $e')),
                          );
                        }
                      },
                child: inProgress ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Xác thực'),
              ),
            ],
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chỉnh sửa thông tin'),
        backgroundColor: const Color(0xFFEE4D2D),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Tên hiển thị',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập tên';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập email';
                  }
                  // optional: kiểm tra định dạng email đơn giản
                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                    return 'Email không hợp lệ';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _loading ? null : _updateProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEE4D2D),
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: _loading
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text(
                        'Lưu thay đổi',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
