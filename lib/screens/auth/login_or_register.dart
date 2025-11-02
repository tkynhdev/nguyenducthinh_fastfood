// lib/screens/auth/login_or_register.dart

import 'package:flutter/material.dart';
import 'package:nguyenducthinh_fastfood/screens/auth/login_screen.dart';
import 'package:nguyenducthinh_fastfood/screens/auth/signup_screen.dart';

// Widget này hoạt động như một "công tắc"
// để chuyển đổi giữa trang Đăng nhập và trang Đăng ký.
class LoginOrRegister extends StatefulWidget {
  const LoginOrRegister({super.key});

  @override
  State<LoginOrRegister> createState() => _LoginOrRegisterState();
}

class _LoginOrRegisterState extends State<LoginOrRegister> {
  // Biến bool để theo dõi trang nào đang được hiển thị.
  // Mặc định là true, tức là hiển thị trang Đăng nhập trước.
  bool showLoginPage = true;

  // Hàm để đảo ngược giá trị của `showLoginPage`.
  // Khi hàm này được gọi, giao diện sẽ được xây dựng lại (rebuild).
  void togglePages() {
    setState(() {
      showLoginPage = !showLoginPage;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Dựa vào giá trị của `showLoginPage` để quyết định hiển thị widget nào.
    if (showLoginPage) {
      // Nếu true, hiển thị LoginScreen.
      // Truyền hàm `togglePages` vào để LoginScreen có thể gọi nó khi người dùng nhấn nút "Đăng ký".
      return LoginScreen(onSignUpTap: togglePages);
    } else {
      // Nếu false, hiển thị SignUpScreen.
      // Truyền hàm `togglePages` vào để SignUpScreen có thể gọi nó khi người dùng nhấn nút "Đăng nhập".
      return SignUpScreen(onLoginTap: togglePages);
    }
  }
}