// lib/screens/order/order_success_screen.dart

import 'package:flutter/material.dart';
// import 'package:nguyenducthinh_fastfood/screens/home_screen.dart'; // Xóa dòng này
import 'package:nguyenducthinh_fastfood/screens/main_screen.dart'; // Thêm dòng này

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.green, size: 100),
            const SizedBox(height: 20),
            const Text(
              'Đặt hàng thành công!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text('Cảm ơn bạn đã mua sắm.'),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                // Quay về trang chủ (MainScreen) và xóa hết các màn hình cũ
                Navigator.of(context).pushAndRemoveUntil(
                  // ================== SỬA LỖI Ở ĐÂY ==================
                  MaterialPageRoute(builder: (context) => const MainScreen()),
                  // ======================================================
                  (Route<dynamic> route) => false,
                );
              },
              child: const Text('Quay về trang chủ'),
            ),
          ],
        ),
      ),
    );
  }
}