// lib/screens/home_screen.dart

// ================== BỔ SUNG LẠI CÁC IMPORT BỊ THIẾU ==================
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:nguyenducthinh_fastfood/models/product.dart';
import 'package:nguyenducthinh_fastfood/services/cart_service.dart';
import 'package:nguyenducthinh_fastfood/services/firestore_service.dart';
import 'package:provider/provider.dart';
// ====================================================================

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final TextEditingController _searchController = TextEditingController();

  String _searchTerm = '';
  String _selectedCategory = 'Tất cả';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchTerm = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Tìm kiếm món ăn...',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.grey[200],
          contentPadding: EdgeInsets.zero,
          suffixIcon: _searchTerm.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => _searchController.clear(),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildCategoryFilters() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestoreService.getCategoriesStream(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        var categories = snapshot.data!.docs;
        return SizedBox(
          height: 50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            itemCount: categories.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                const categoryName = 'Tất cả';
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: ChoiceChip(
                    label: const Text(categoryName),
                    selected: _selectedCategory == categoryName,
                    onSelected: (selected) => setState(() => _selectedCategory = categoryName),
                  ),
                );
              }
              final category = categories[index - 1];
              final categoryName = category['name'];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: ChoiceChip(
                  label: Text(categoryName),
                  selected: _selectedCategory == categoryName,
                  onSelected: (selected) => setState(() => _selectedCategory = categoryName),
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildSearchBar(),
        _buildCategoryFilters(),
        const Divider(height: 1, indent: 8, endIndent: 8),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _firestoreService.getProductsStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Đã xảy ra lỗi: ${snapshot.error}'));
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(child: Text('Chưa có sản phẩm nào.'));
              }

              var products = snapshot.data!.docs;
              if (_selectedCategory != 'Tất cả') {
                products = products.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return data['category'] == _selectedCategory;
                }).toList();
              }
              if (_searchTerm.isNotEmpty) {
                products = products.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return (data['name'] as String).toLowerCase().contains(_searchTerm.toLowerCase());
                }).toList();
              }
              if (products.isEmpty) {
                return const Center(child: Text("Không tìm thấy sản phẩm phù hợp."));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(8.0),
                itemCount: products.length,
                itemBuilder: (context, index) {
                  DocumentSnapshot productDoc = products[index];
                  Map<String, dynamic> productData = productDoc.data() as Map<String, dynamic>;
                  final Product product = Product(
                    id: productDoc.id,
                    name: productData['name'] ?? 'Không có tên',
                    price: (productData['price'] ?? 0.0).toDouble(),
                    imageUrl: productData['imageUrl'] ?? '',
                  );

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    elevation: 3,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(10),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8.0),
                        child: Image.network(
                          product.imageUrl,
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                width: 80,
                                height: 80,
                                color: Colors.grey[200],
                                child: Icon(Icons.fastfood, size: 40, color: Colors.grey[600]),
                              ),
                        ),
                      ),
                      title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      subtitle: Text('${product.price.toStringAsFixed(0)} VNĐ', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600)),
                      trailing: IconButton(
                        icon: Icon(Icons.add_shopping_cart, color: Theme.of(context).colorScheme.primary),
                        onPressed: () {
                          final cartService = Provider.of<CartService>(context, listen: false);
                          cartService.addItem(
                            productId: product.id,
                            name: product.name,
                            price: product.price,
                            imageUrl: product.imageUrl,
                          );
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Đã thêm "${product.name}" vào giỏ hàng!'),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}