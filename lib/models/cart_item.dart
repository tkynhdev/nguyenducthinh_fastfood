// lib/models/cart_item.dart

import 'package:nguyenducthinh_fastfood/models/product.dart';

class CartItem {
  final String id; // Dùng id của Product để dễ quản lý
  final String name;
  final double price;
  final String imageUrl;
  int quantity;

  CartItem({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.quantity,
  });

  // Tiện ích: Tạo một CartItem từ một Product
  factory CartItem.fromProduct(Product product) {
    return CartItem(
      id: product.id,
      name: product.name,
      price: product.price,
      imageUrl: product.imageUrl,
      quantity: 1, // Mặc định khi thêm vào giỏ là 1
    );
  }
}