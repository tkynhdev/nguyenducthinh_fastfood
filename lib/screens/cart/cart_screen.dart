// lib/screens/cart/cart_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:nguyenducthinh_fastfood/screens/order/order_success_screen.dart';
import 'package:nguyenducthinh_fastfood/services/auth_service.dart';
import 'package:nguyenducthinh_fastfood/services/cart_service.dart';
import 'package:nguyenducthinh_fastfood/services/firestore_service.dart';
import 'package:provider/provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cartService = Provider.of<CartService>(context);
    final firestoreService = FirestoreService();
    final authService = AuthService();

    final cartItems = cartService.items.values.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Giỏ hàng của bạn'),
      ),
      body: cartItems.isEmpty
          ? const Center(
              child: Text(
                'Giỏ hàng của bạn đang trống!',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                item.imageUrl,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.image_not_supported),
                              ),
                            ),
                            title: Text(item.name),
                            subtitle: Text('${item.price.toStringAsFixed(0)} VNĐ'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: () {
                                    cartService.removeSingleItem(item.id);
                                  },
                                ),
                                Text(item.quantity.toString(), style: const TextStyle(fontSize: 16)),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline),
                                  onPressed: () {
                                    cartService.addItem(
                                      productId: item.id,
                                      name: item.name,
                                      price: item.price,
                                      imageUrl: item.imageUrl,
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Card(
                  margin: const EdgeInsets.all(15),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Tổng cộng', style: TextStyle(fontSize: 20)),
                        const Spacer(),
                        Chip(
                          label: Text(
                            '${cartService.totalAmount.toStringAsFixed(0)} VNĐ',
                            style: TextStyle(
                              color: Theme.of(context).primaryTextTheme.titleLarge?.color,
                            ),
                          ),
                          backgroundColor: Theme.of(context).primaryColor,
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: cartService.items.isEmpty
                              ? null
                              : () async {
                                  final user = authService.getCurrentUser();
                                  if (user == null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Vui lòng đăng nhập để đặt hàng')),
                                    );
                                    return;
                                  }

                                  final orderData = {
                                    'userId': user.uid,
                                    'userEmail': user.email,
                                    'items': cartItems.map((item) => {
                                      'productId': item.id,
                                      'name': item.name,
                                      'quantity': item.quantity,
                                      'price': item.price,
                                    }).toList(),
                                    'totalAmount': cartService.totalAmount,
                                    'status': 'pending', // Trạng thái: chờ xác nhận
                                    'orderDate': Timestamp.now(),
                                  };

                                  try {
                                    await firestoreService.placeOrder(orderData);
                                    cartService.clearCart();
                                    Navigator.of(context).pushReplacement(
                                      MaterialPageRoute(builder: (context) => const OrderSuccessScreen()),
                                    );
                                  } catch (e) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Đặt hàng thất bại: ${e.toString()}')),
                                    );
                                  }
                                },
                          child: const Text('ĐẶT HÀNG'),
                        )
                      ],
                    ),
                  ),
                )
              ],
            ),
    );
  }
}