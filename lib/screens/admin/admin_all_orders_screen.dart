// lib/screens/admin/admin_all_orders_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nguyenducthinh_fastfood/services/firestore_service.dart';

class AdminAllOrdersScreen extends StatelessWidget {
  const AdminAllOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();

    return StreamBuilder<QuerySnapshot>(
      stream: firestoreService.getAllOrdersStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text("Đã xảy ra lỗi: ${snapshot.error}"));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("Không có đơn hàng nào."));
        }

        final orders = snapshot.data!.docs;

        return ListView.builder(
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final orderDoc = orders[index];
            final orderData = orderDoc.data() as Map<String, dynamic>;

            final orderDate = (orderData['orderDate'] as Timestamp).toDate();
            final formattedDate = DateFormat('dd/MM/yyyy HH:mm').format(orderDate);
            final userEmail = orderData['userEmail'] ?? 'Không rõ email';
            final totalAmount = orderData['totalAmount'] ?? 0.0;
            final currentStatus = orderData['status'] ?? 'pending';
            final userId = orderData['userId']; // Lấy userId

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Đơn hàng của: $userEmail", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const Divider(),
                    Text("Ngày đặt: $formattedDate"),
                    const SizedBox(height: 8),
                    Text("Tổng tiền: ${totalAmount.toStringAsFixed(0)} VNĐ"),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Trạng thái:", style: TextStyle(fontWeight: FontWeight.w600)),
                        _StatusDropdown(
                          currentStatus: currentStatus,
                          onChanged: (newStatus) {
                            if (newStatus != null && userId != null) {
                              // Truyền thêm userId
                              firestoreService.updateOrderStatus(orderDoc.id, userId, newStatus);
                            }
                          },
                        ),
                      ],
                    )
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _StatusDropdown extends StatelessWidget {
  final String currentStatus;
  final ValueChanged<String?> onChanged;

  const _StatusDropdown({required this.currentStatus, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final List<String> statuses = ['pending', 'processing', 'delivering', 'completed', 'cancelled'];
    final Map<String, String> statusDisplay = {
      'pending': 'Chờ xác nhận',
      'processing': 'Đang chuẩn bị',
      'delivering': 'Đang giao',
      'completed': 'Hoàn thành',
      'cancelled': 'Đã hủy',
    };

    return DropdownButton<String>(
      value: currentStatus,
      items: statuses.map<DropdownMenuItem<String>>((String value) {
        return DropdownMenuItem<String>(value: value, child: Text(statusDisplay[value] ?? value));
      }).toList(),
      onChanged: onChanged,
    );
  }
}