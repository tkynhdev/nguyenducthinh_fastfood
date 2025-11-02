// lib/screens/auth/login_screen.dart

import 'package:flutter/material.dart';
import 'package:nguyenducthinh_fastfood/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  // ================== BỔ SUNG ==================
  // 1. Khai báo một biến để nhận hàm callback
  final VoidCallback onSignUpTap;

  // 2. Cập nhật constructor để yêu cầu truyền vào hàm này
  const LoginScreen({super.key, required this.onSignUpTap});
  // ===============================================

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  void _login() async {
    // ... (logic hàm _login giữ nguyên, không cần sửa)
     if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng điền đầy đủ thông tin')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _authService.signInWithEmailPassword(
        _emailController.text,
        _passwordController.text,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll("Exception: ", ""))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Đăng nhập")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Mật khẩu', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 32),
            _isLoading
                ? const CircularProgressIndicator()
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _login,
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                      child: const Text('Đăng nhập'),
                    ),
                  ),
            TextButton(
              // ================== BỔ SUNG ==================
              // 3. Sử dụng hàm callback đã nhận được
              onPressed: widget.onSignUpTap, 
              // ===============================================
              child: const Text('Chưa có tài khoản? Đăng ký ngay'),
            )
          ],
        ),
      ),
    );
  }
}