// lib/screens/profile/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nguyenducthinh_fastfood/auth_gate.dart';
import 'package:nguyenducthinh_fastfood/services/auth_service.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _signOut(BuildContext context) async {
    final authService = Provider.of<AuthService>(context, listen: false);
    await authService.signOut();
    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const AuthGate()),
        (Route<dynamic> route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.getCurrentUser();

    if (user == null) {
      return const Center(child: Text("Không tìm thấy thông tin người dùng."));
    }

    final userDocStream = FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots();

    // Bỏ Scaffold và AppBar, trả về StreamBuilder trực tiếp
    return StreamBuilder<DocumentSnapshot>(
      stream: userDocStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Center(child: Text("Không tìm thấy dữ liệu người dùng."));
        }
        final userData = snapshot.data!.data() as Map<String, dynamic>;
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: CircleAvatar(radius: 50, child: Icon(Icons.person, size: 50))),
              const SizedBox(height: 20),
              const Text("Thông tin cá nhân", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const Divider(height: 20, thickness: 1),
              InfoTile(icon: Icons.person_outline, label: "Họ và tên", value: userData['fullName'] ?? 'Chưa cập nhật'),
              InfoTile(icon: Icons.email_outlined, label: "Email", value: userData['email'] ?? 'Không có'),
              InfoTile(icon: Icons.verified_user_outlined, label: "Vai trò", value: userData['role'] ?? 'Không rõ'),
              const Spacer(),
              ElevatedButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text("Đăng xuất"),
                onPressed: () => _signOut(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[400],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Widget InfoTile
class InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const InfoTile({super.key, required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(children: [
        Icon(icon, color: Colors.grey[600]),
        const SizedBox(width: 16),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        ]),
      ]),
    );
  }
}