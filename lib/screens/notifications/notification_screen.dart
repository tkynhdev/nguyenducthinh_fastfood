// lib/screens/notifications/notification_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nguyenducthinh_fastfood/services/auth_service.dart';
import 'package:nguyenducthinh_fastfood/services/firestore_service.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final firestoreService = FirestoreService();
    final user = authService.getCurrentUser();

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Thông báo")),
        body: const Center(child: Text("Vui lòng đăng nhập.")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Thông báo"),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // StreamBuilder này lắng nghe TẤT CẢ thông báo
        stream: firestoreService.getAllNotificationsStream(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Đã xảy ra lỗi: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Bạn không có thông báo nào."));
          }

          final notifications = snapshot.data!.docs;

          return ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notifDoc = notifications[index];
              final notifData = notifDoc.data() as Map<String, dynamic>;
              final bool isRead = notifData['isRead'];

              return ListTile(
                // Thay đổi màu sắc và icon dựa trên trạng thái isRead
                tileColor: isRead ? null : Colors.orange.withOpacity(0.1),
                leading: Icon(
                  isRead ? Icons.notifications_none : Icons.notifications_active,
                  color: isRead ? Colors.grey : Theme.of(context).primaryColor,
                ),
                title: Text(
                  notifData['title'] ?? 'Không có tiêu đề',
                  style: TextStyle(fontWeight: isRead ? FontWeight.normal : FontWeight.bold),
                ),
                subtitle: Text(notifData['body'] ?? 'Không có nội dung'),
                trailing: Text(
                  DateFormat('dd/MM HH:mm').format((notifData['createdAt'] as Timestamp).toDate()),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                // Chỉ đánh dấu là đã đọc KHI người dùng nhấn vào
                onTap: () {
                  if (!isRead) {
                    firestoreService.markNotificationAsRead(notifDoc.id);
                  }
                  // Trong tương lai, có thể điều hướng đến chi tiết đơn hàng ở đây
                },
              );
            },
          );
        },
      ),
    );
  }
}