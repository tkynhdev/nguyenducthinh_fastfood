// lib/screens/order/order_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class OrderDetailScreen extends StatelessWidget {
  // Màn hình này sẽ nhận dữ liệu của đơn hàng từ màn hình Lịch sử
  final Map<String, dynamic> orderData;
  final String orderId;

  const OrderDetailScreen({
    super.key,
    required this.orderData,
    required this.orderId,
  });

  // Helper widget để hiển thị trạng thái (giống hệt bên OrderHistoryScreen)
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
      label: Text(chipText, style: const TextStyle(color: Colors.white)),
      backgroundColor: chipColor,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Trích xuất dữ liệu từ map để dễ sử dụng
    final orderDate = (orderData['orderDate'] as Timestamp).toDate();
    final formattedDate = DateFormat('dd/MM/yyyy HH:mm').format(orderDate);
    final totalAmount = orderData['totalAmount'];
    final status = orderData['status'];
    // Lấy danh sách các món hàng
    final List<dynamic> items = orderData['items'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết Đơn hàng'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Phần thông tin chung
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Mã đơn hàng:', style: TextStyle(fontWeight: FontWeight.bold)),
                        SelectableText(orderId, style: const TextStyle(color: Colors.grey)),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Ngày đặt:', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(formattedDate),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Trạng thái:', style: TextStyle(fontWeight: FontWeight.bold)),
                        _getStatusChip(status),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Phần danh sách các món đã đặt
            const Text('CÁC MÓN ĐÃ ĐẶT', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ListView.builder(
              // Tắt scrolling của ListView này vì đã có SingleChildScrollView ở ngoài
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    title: Text(item['name']),
                    subtitle: Text('Số lượng: ${item['quantity']}'),
                    trailing: Text('${(item['price'] as double).toStringAsFixed(0)} VNĐ'),
                  ),
                );
              },
            ),
            const Divider(height: 30, thickness: 1),

            // Phần tổng kết
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('TỔNG CỘNG:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text(
                  '${(totalAmount as double).toStringAsFixed(0)} VNĐ',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}