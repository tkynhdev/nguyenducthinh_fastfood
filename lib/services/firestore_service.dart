// lib/services/firestore_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- Các hàm cho Sản phẩm và Danh mục ---
  Stream<QuerySnapshot> getProductsStream() {
    return _firestore.collection('products').orderBy('name').snapshots();
  }
  Future<void> addProduct(Map<String, dynamic> productData) async {
    await _firestore.collection('products').add(productData);
  }
  Future<void> updateProduct(String productId, Map<String, dynamic> productData) async {
    await _firestore.collection('products').doc(productId).update(productData);
  }
  Future<void> deleteProduct(String productId) async {
    await _firestore.collection('products').doc(productId).delete();
  }
  Stream<QuerySnapshot> getCategoriesStream() {
    return _firestore.collection('categories').orderBy('name').snapshots();
  }

  // --- Các hàm cho Đơn hàng ---
  Stream<QuerySnapshot> getOrdersStreamForUser(String userId) {
    return _firestore.collection('orders').where('userId', isEqualTo: userId).orderBy('orderDate', descending: true).snapshots();
  }
  Future<void> placeOrder(Map<String, dynamic> orderData) async {
    await _firestore.collection('orders').add(orderData);
  }
  Stream<QuerySnapshot> getAllOrdersStream() {
    return _firestore.collection('orders').orderBy('orderDate', descending: true).snapshots();
  }

  // Cập nhật trạng thái đơn hàng và TỰ ĐỘNG TẠO THÔNG BÁO
  Future<void> updateOrderStatus(String orderId, String userId, String newStatus) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({'status': newStatus});

      final statusDisplay = {
        'processing': 'đang được chuẩn bị',
        'delivering': 'đang được giao đi',
        'completed': 'đã hoàn thành',
        'cancelled': 'đã bị hủy',
      };
      
      if (statusDisplay.containsKey(newStatus)) {
        final notificationData = {
          'userId': userId,
          'title': 'Cập nhật đơn hàng!',
          'body': 'Đơn hàng mã ${orderId.substring(0, 6)}... của bạn đã chuyển sang trạng thái ${statusDisplay[newStatus]}.',
          'isRead': false,
          'createdAt': Timestamp.now(),
        };
        await _firestore.collection('notifications').add(notificationData);
      }
    } catch (e) {
      print('Lỗi khi cập nhật trạng thái hoặc tạo thông báo: $e');
      throw Exception('Không thể hoàn thành thao tác.');
    }
  }
  
  // --- Các hàm mới cho Thông báo ---
  Stream<QuerySnapshot> getUnreadNotificationsStream(String userId) {
    return _firestore.collection('notifications').where('userId', isEqualTo: userId).where('isRead', isEqualTo: false).snapshots();
  }
  
  Stream<QuerySnapshot> getAllNotificationsStream(String userId) {
    return _firestore.collection('notifications').where('userId', isEqualTo: userId).orderBy('createdAt', descending: true).snapshots();
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    await _firestore.collection('notifications').doc(notificationId).update({'isRead': true});
  }
}