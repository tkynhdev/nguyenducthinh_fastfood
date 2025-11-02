// lib/screens/admin/admin_dashboard_page.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nguyenducthinh_fastfood/services/firestore_service.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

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
          return const Center(child: Text('Không thể tải dữ liệu thống kê.'));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('Chưa có đơn hàng nào để thống kê.'));
        }

        // --- Logic tính toán ---
        final orders = snapshot.data!.docs;
        final now = DateTime.now();
        final startOfToday = DateTime(now.year, now.month, now.day);

        // Lọc các đơn hàng trong ngày hôm nay
        final todayOrders = orders.where((doc) {
          final orderDate = (doc['orderDate'] as Timestamp).toDate();
          return orderDate.isAfter(startOfToday);
        }).toList();

        // Tính tổng doanh thu hôm nay
        double todayRevenue = todayOrders.fold(0, (sum, doc) => sum + (doc['totalAmount'] ?? 0.0));
        int todayOrderCount = todayOrders.length;
        
        // Lấy 5 đơn hàng gần nhất
        final recentOrders = orders.take(5).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Phần thẻ thống kê ---
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: 'Doanh thu hôm nay',
                      value: '${todayRevenue.toStringAsFixed(0)} VNĐ',
                      icon: Icons.monetization_on,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: StatCard(
                      title: 'Đơn hàng hôm nay',
                      value: todayOrderCount.toString(),
                      icon: Icons.receipt,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // --- Phần đơn hàng gần đây ---
              const Text(
                'Đơn hàng gần đây',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: recentOrders.length,
                itemBuilder: (context, index) {
                  final order = recentOrders[index];
                  final orderData = order.data() as Map<String, dynamic>;
                  final date = (orderData['orderDate'] as Timestamp).toDate();
                  return Card(
                    child: ListTile(
                      title: Text(orderData['userEmail'] ?? 'Khách lẻ'),
                      subtitle: Text(DateFormat('dd/MM/yyyy HH:mm').format(date)),
                      trailing: Text(
                        '${(orderData['totalAmount'] as double).toStringAsFixed(0)} VNĐ',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

// Widget tái sử dụng cho các thẻ thống kê
class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}