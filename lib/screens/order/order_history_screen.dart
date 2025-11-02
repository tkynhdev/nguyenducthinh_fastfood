// lib/screens/order/order_history_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nguyenducthinh_fastfood/screens/order/order_detail_screen.dart';
import 'package:nguyenducthinh_fastfood/services/auth_service.dart';
import 'package:nguyenducthinh_fastfood/services/firestore_service.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  Widget _getStatusChip(String status) {
    Color chipColor;
    String chipText;

    switch (status) {
      case 'pending': chipColor = Colors.orange; chipText = 'Chờ xác nhận'; break;
      case 'processing': chipColor = Colors.blue; chipText = 'Đang chuẩn bị'; break;
      case 'delivering': chipColor = Colors.purple; chipText = 'Đang giao'; break;
      case 'completed': chipColor = Colors.green; chipText = 'Hoàn thành'; break;
      case 'cancelled': chipColor = Colors.red; chipText = 'Đã hủy'; break;
      default: chipColor = Colors.grey; chipText = 'Không rõ';
    }

    return Chip(
      label: Text(chipText, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      backgroundColor: chipColor,
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final firestoreService = FirestoreService();
    final user = authService.getCurrentUser();

    if (user == null) {
      return const Center(child: Text("Vui lòng đăng nhập để xem lịch sử đơn hàng."));
    }

    // Bỏ Scaffold và AppBar, trả về StreamBuilder trực tiếp
    return StreamBuilder<QuerySnapshot>(
      stream: firestoreService.getOrdersStreamForUser(user.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text("Đã xảy ra lỗi: ${snapshot.error}"));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("Bạn chưa có đơn hàng nào."));
        }

        final orders = snapshot.data!.docs;

        return ListView.builder(
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final orderDoc = orders[index];
            final orderData = orderDoc.data() as Map<String, dynamic>;

            final orderDate = (orderData['orderDate'] as Timestamp).toDate();
            final formattedDate = DateFormat('dd/MM/yyyy HH:mm').format(orderDate);

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              elevation: 3,
              child: ListTile(
                title: Text("Đơn hàng ngày: $formattedDate", style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text("Tổng tiền: ${orderData['totalAmount'].toStringAsFixed(0)} VNĐ"),
                trailing: _getStatusChip(orderData['status']),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => OrderDetailScreen(
                        orderData: orderData,
                        orderId: orderDoc.id,
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}