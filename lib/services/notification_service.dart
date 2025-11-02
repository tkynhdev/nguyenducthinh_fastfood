// lib/services/notification_service.dart

// ================== SỬA LỖI IMPORT Ở ĐÂY ==================
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
// =========================================================

class NotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  Future<void> initNotifications() async {
    await _firebaseMessaging.requestPermission();

    final fcmToken = await _firebaseMessaging.getToken();
    
    print('=============================================');
    print('FCM Token: $fcmToken');
    print('=============================================');
        
    await _saveTokenToDatabase(fcmToken);

    _firebaseMessaging.onTokenRefresh.listen(_saveTokenToDatabase);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Thông báo nhận được khi đang mở app!');
      if (message.notification != null) {
        print('Tiêu đề: ${message.notification!.title}');
        print('Nội dung: ${message.notification!.body}');
      }
    });
  }

  Future<void> _saveTokenToDatabase(String? token) async {
    if (token == null) return;

    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      try {
        await FirebaseFirestore.instance.collection('users').doc(userId).update({
          'fcmToken': token,
        });
        print('Đã lưu/cập nhật FCM Token cho user: $userId');
      } catch (e) {
        // Có thể user mới đăng ký chưa có document, chúng ta dùng set thay vì update
        if (e is FirebaseException && e.code == 'not-found') {
          await FirebaseFirestore.instance.collection('users').doc(userId).set({
            'fcmToken': token,
          }, SetOptions(merge: true)); // merge: true để không ghi đè các trường khác
          print('Đã tạo và lưu FCM Token cho user mới: $userId');
        } else {
          print('Lỗi khi lưu token: $e');
        }
      }
    }
  }
}