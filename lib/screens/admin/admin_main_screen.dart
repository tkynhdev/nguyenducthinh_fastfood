// lib/screens/admin/admin_main_screen.dart

import 'package:flutter/material.dart';
import 'package:nguyenducthinh_fastfood/auth_gate.dart'; // Đảm bảo đã import
import 'package:nguyenducthinh_fastfood/screens/admin/admin_all_orders_screen.dart';
import 'package:nguyenducthinh_fastfood/screens/admin/admin_dashboard_page.dart';
import 'package:nguyenducthinh_fastfood/screens/admin/admin_product_screen.dart';
import 'package:nguyenducthinh_fastfood/services/auth_service.dart';
import 'package:nguyenducthinh_fastfood/services/notification_service.dart';
import 'package:provider/provider.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _selectedIndex = 0;
  
  static const List<Widget> _adminPages = <Widget>[
    AdminDashboardPage(),
    AdminAllOrdersScreen(),
    AdminProductScreen(),
  ];

  static const List<String> _pageTitles = [
    'Tổng quan',
    'Tất cả Đơn hàng',
    'Quản lý Sản phẩm',
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // ================== HÀM ĐĂNG XUẤT ĐÚNG ==================
  void _signOut(BuildContext context) async {
    final authService = Provider.of<AuthService>(context, listen: false);
    
    // Thực hiện đăng xuất ở phía sau
    await authService.signOut();

    // Kiểm tra `mounted` trước khi điều hướng
    if (context.mounted) {
      // Điều hướng về AuthGate và xóa tất cả các màn hình cũ
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const AuthGate()),
        (route) => false,
      );
    }
  }
  // =======================================================

  @override
  void initState() {
    super.initState();
    // Khởi tạo dịch vụ thông báo (nếu cần cho admin)
    NotificationService().initNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_pageTitles[_selectedIndex]),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            // Gọi hàm _signOut và truyền BuildContext vào
            onPressed: () => _signOut(context),
          ),
        ],
      ),
      body: _adminPages.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Tổng quan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Đơn hàng',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fastfood),
            label: 'Sản phẩm',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}