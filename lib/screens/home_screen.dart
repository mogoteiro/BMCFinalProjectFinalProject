import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/widgets/product_card.dart';
import 'package:ecommerce_app/screens/product_detail_screen.dart';
import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:ecommerce_app/screens/cart_screen.dart';
import 'package:ecommerce_app/screens/admin_panel_screen.dart';
import 'package:ecommerce_app/screens/order_history_screen.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_app/screens/profile_screen.dart';
import 'package:ecommerce_app/widgets/notification_icon.dart';
import 'package:ecommerce_app/screens/chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  PreferredSizeWidget _buildAppBar(String userRole) {
    return AppBar(
      // Show logo and greeting side-by-side to avoid replacing the entire
      // AppBar with the logo only (which made the app appear "stuck").
      title: Row(
        children: [
          Image.asset('assets/images/splash_logo.png', height: 40),
          const SizedBox(width: 8),
          Expanded(
            child: Text(_currentUser != null
                ? 'Welcome, ${_currentUser.email ?? ''}'
                : 'Home'),
          ),
        ],
      ),
      actions: [
        const NotificationIcon(),
        Consumer<CartProvider>(
          builder: (context, cart, child) {
            return Badge(
              label: Text(cart.itemCount.toString()),
              isLabelVisible: cart.itemCount > 0,
              child: IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const CartScreen()),
                ),
              ),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.receipt_long),
          tooltip: 'My Orders',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const OrderHistoryScreen()),
          ),
        ),
        if (userRole == 'admin')
          IconButton(
            icon: const Icon(Icons.admin_panel_settings),
            tooltip: 'Admin Panel',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const AdminPanelScreen()),
            ),
          ),
        IconButton(
          icon: const Icon(Icons.person_outline),
          tooltip: 'Profile',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const ProfileScreen()),
          ),
        ),
      ],
    );
  }

  Widget _buildFloatingActionButton(String userRole) {
    // Hide FAB if not a regular user or if there's no authenticated user.
    if (userRole != 'user' || _currentUser == null) return const SizedBox();

    return StreamBuilder<DocumentSnapshot>(
  stream: _firestore.collection('chats').doc(_currentUser.uid).snapshots(),
      builder: (context, snapshot) {
        // _currentUser is non-null here (guard above)
        
        int unreadCount = 0;
        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>?;
          if (data != null) {
            unreadCount = data['unreadByUserCount'] ?? 0;
          }
        }

        return Badge(
          label: Text('$unreadCount'),
          isLabelVisible: unreadCount > 0,
          child: FloatingActionButton.extended(
            icon: const Icon(Icons.support_agent),
            label: const Text('Contact Admin'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => ChatScreen(chatRoomId: _currentUser.uid),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: _firestore
          .collection('users')
          .doc(_currentUser?.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final data = snapshot.data?.data() as Map<String, dynamic>?;
        final userRole = data?['role'] as String? ?? 'user';

        return Scaffold(
          appBar: _buildAppBar(userRole),
          body: StreamBuilder<QuerySnapshot>(
            stream: _firestore
                .collection('products')
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              final docs = snapshot.data?.docs ?? [];
              if (docs.isEmpty) {
                return const Center(
                  child: Text('No products found. Add some in the Admin Panel!'),
                );
              }

              return GridView.builder(
                padding: const EdgeInsets.all(10.0),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 3 / 4,
                ),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  final productData = doc.data() as Map<String, dynamic>;
                  final name = productData['name']?.toString() ?? 'Untitled';
                  final imageUrl = productData['imageUrl']?.toString() ?? '';
                  final price = productData['price'] is num
                      ? (productData['price'] as num).toDouble()
                      : double.tryParse(productData['price']?.toString() ?? '') ?? 0.0;

                  return ProductCard(
                    productName: name,
                    price: price,
                    imageUrl: imageUrl,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ProductDetailScreen(
                          productData: productData,
                          productId: doc.id,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
          floatingActionButton: _buildFloatingActionButton(userRole),
        );
      },
    );
  }
}