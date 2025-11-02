// lib/auth_gate.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:nguyenducthinh_fastfood/screens/admin/admin_main_screen.dart'; // Thay đổi import
import 'package:nguyenducthinh_fastfood/screens/auth/login_or_register.dart';
import 'package:nguyenducthinh_fastfood/screens/main_screen.dart';
import 'package:nguyenducthinh_fastfood/services/auth_service.dart';
import 'package:provider/provider.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);

    return StreamBuilder<User?>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const LoginOrRegister();
        }
        return RoleBasedRedirect(userId: snapshot.data!.uid);
      },
    );
  }
}

class RoleBasedRedirect extends StatelessWidget {
  final String userId;
  const RoleBasedRedirect({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);

    return FutureBuilder<String?>(
      future: authService.getUserRole(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasError) {
          return const Scaffold(body: Center(child: Text("Đã xảy ra lỗi khi xác thực vai trò.")));
        }

        final role = snapshot.data;

        if (role == 'admin') {
          // Điều hướng đến màn hình Admin chính có thanh điều hướng
          return const AdminMainScreen();
        } else {
          return const MainScreen();
        }
      },
    );
  }
}