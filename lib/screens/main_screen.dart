// lib/screens/main_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:nguyenducthinh_fastfood/screens/cart/cart_screen.dart'; // Thêm import này
import 'package:nguyenducthinh_fastfood/screens/home_screen.dart';
import 'package:nguyenducthinh_fastfood/screens/notifications/notification_screen.dart';
import 'package:nguyenducthinh_fastfood/screens/order/order_history_screen.dart';
import 'package:nguyenducthinh_fastfood/screens/profile/profile_screen.dart';
import 'package:nguyenducthinh_fastfood/services/auth_service.dart';
import 'package:nguyenducthinh_fastfood/services/cart_service.dart'; // Thêm import này
import 'package:nguyenducthinh_fastfood/services/firestore_service.dart';
import 'package:provider/provider.dart'; // Thêm import này

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _widgetOptions = <Widget>[
    HomeScreen(),
    OrderHistoryScreen(),
    ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
  
  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final firestoreService = FirestoreService();
    final user = authService.getCurrentUser();

    return Scaffold(
      appBar: AppBar(
        title: Text(_getAppBarTitle(_selectedIndex)),
        automaticallyImplyLeading: false,
        actions: [
          // ================== THÊM LẠI NÚT GIỎ HÀNG ==================
          // Chỉ hiển thị nút Giỏ hàng khi đang ở tab Thực đơn (index = 0)
          if (_selectedIndex == 0)
            Consumer<CartService>(
              builder: (context, cartService, child) => Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const CartScreen()),
                      );
                    },
                  ),
                  if (cartService.itemCount > 0)
                    Positioned(
                      right: 5,
                      top: 5,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                        child: Text(
                          cartService.itemCount.toString(),
                          style: const TextStyle(color: Colors.white, fontSize: 10),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          // ==========================================================

          // Nút Chuông thông báo
          if (user != null)
            StreamBuilder<QuerySnapshot>(
              stream: firestoreService.getUnreadNotificationsStream(user.uid),
              builder: (context, snapshot) {
                final hasUnread = snapshot.hasData && snapshot.data!.docs.isNotEmpty;
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationScreen()));
                      },
                    ),
                    if (hasUnread)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                        ),
                      )
                  ],
                );
              },
            ),
        ],
      ),
      body: _widgetOptions.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.fastfood), label: 'Thực đơn'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Đơn hàng'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Tài khoản'),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }

  String _getAppBarTitle(int index) {
    switch (index) {
      case 0: return 'Thực đơn';
      case 1: return 'Lịch sử Đơn hàng';
      case 2: return 'Tài khoản';
      default: return 'Fast Food';
    }
  }
}