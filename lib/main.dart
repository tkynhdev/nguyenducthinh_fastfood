// lib/main.dart

import 'package:flutter/material.dart';
// ================== BỔ SUNG CÁC IMPORT BỊ THIẾU ==================
import 'package:firebase_core/firebase_core.dart';
import 'package:nguyenducthinh_fastfood/firebase_options.dart'; // Import file cấu hình
// ===============================================================
import 'package:nguyenducthinh_fastfood/auth_gate.dart';
import 'package:nguyenducthinh_fastfood/services/auth_service.dart';
import 'package:nguyenducthinh_fastfood/services/cart_service.dart';
import 'package:provider/provider.dart';


void main() async {
  // Đảm bảo Flutter binding đã được khởi tạo
  WidgetsFlutterBinding.ensureInitialized();
  // Khởi tạo Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform, // Dòng này giờ sẽ hết lỗi
  );
  
  // Chạy ứng dụng và bọc các Provider ở cấp cao nhất
  runApp(
    MultiProvider(
      providers: [
        // Cung cấp AuthService cho toàn bộ ứng dụng
        Provider<AuthService>(
          create: (_) => AuthService(),
        ),
        // Cung cấp CartService
        ChangeNotifierProvider<CartService>(
          create: (_) => CartService(),
        ),
      ],
      child: const MyApp(), // Chạy widget MyApp bên trong Provider
    ),
  );
}

// MyApp bây giờ chỉ chứa MaterialApp
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fast Food App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      // AuthGate sẽ là widget quyết định màn hình nào được hiển thị
      home: const AuthGate(),
    );
  }
}