import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class SellerOrdersScreen extends StatefulWidget {
  const SellerOrdersScreen({super.key});

  @override
  State<SellerOrdersScreen> createState() => _SellerOrdersScreenState();
}

class _SellerOrdersScreenState extends State<SellerOrdersScreen> {
  late Future<List<Map<String, dynamic>>> _sellerOrders;

  @override
  void initState() {
    super.initState();
    _sellerOrders = _fetchSellerOrders();
  }

  Future<List<Map<String, dynamic>>> _fetchSellerOrders() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print('❌ No user logged in');
        return [];
      }

      // Get seller_id from database using Firebase UID
      final userResponse = await ApiService.getUserByFirebaseUID(
        firebaseUid: user.uid,
      );

      if (!userResponse['success']) {
        print('❌ Failed to get user info');
        return [];
      }

      final sellerId = userResponse['data']['id'];
      print('✅ Seller ID: $sellerId');

      final response = await ApiService.getOrders();
      print('📦 API Response: $response');
      
      if (response['success']) {
        final allOrders = List<Map<String, dynamic>>.from(response['data'] ?? []);
        print('📦 Total orders: ${allOrders.length}');
        
        // Filter orders that contain products from this seller
        final sellerOrders = <Map<String, dynamic>>[];
        
        for (var order in allOrders) {
          final items = order['items'] as List?;
          if (items != null) {
            print('📦 Order ${order['id']} has ${items.length} items');
            for (var item in items) {
              print('   Item keys: ${item.keys.toList()}');
              print('   Item data: $item');
              print('   Item: ${item['product_name']}, seller_id: ${item['seller_id']}');
            }
            
            final hasSellerItems = items.any((item) => 
              item['seller_id'] == sellerId || item['seller_id'].toString() == sellerId.toString()
            );
            
            if (hasSellerItems) {
              print('✅ Order ${order['id']} belongs to seller $sellerId');
              sellerOrders.add(order);
            } else {
              print('❌ Order ${order['id']} does NOT belong to seller $sellerId');
            }
          }
        }
        
        print('✅ Seller orders found: ${sellerOrders.length}');
        return sellerOrders;
      }
      
      print('❌ Failed to get orders');
      return [];
    } catch (e) {
      print('❌ Error fetching seller orders: $e');
      return [];
    }
  }

  void _refreshOrders() {
    setState(() {
      _sellerOrders = _fetchSellerOrders();
    });
  }

  Future<void> _updateOrderStatus(int orderId, String newStatus) async {
    try {
      print('🔄 Updating order $orderId to status: $newStatus');
      final response = await ApiService.updateOrderStatus(
        orderId: orderId,
        status: newStatus,
      );
      
      print('📦 Update response: $response');
      
      if (response['success']) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response['message'] ?? 'Order status updated'),
              backgroundColor: Colors.green,
            ),
          );
          _refreshOrders();
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${response['message']}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Error updating order: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Incoming Orders'),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: () async => _refreshOrders(),
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _sellerOrders,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.receipt, size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text('No orders yet'),
                    const SizedBox(height: 32),
                    ElevatedButton.icon(
                      onPressed: _refreshOrders,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Refresh'),
                    ),
                  ],
                ),
              );
            }

            final orders = snapshot.data!;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ...orders.map((order) {
                    final status = order['status'] ?? 'pending';
                    final totalAmount = order['total_amount'] ?? 0;
                    final createdAt = order['created_at'] ?? 'N/A';
                    final items = order['items'] as List? ?? [];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Order Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Order #${order['id']}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    createdAt,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(status).withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  status.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: _getStatusColor(status),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Order Items
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Items:',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                ...items
                                    .map((item) => Text(
                                      '• ${item['product_name']} (Qty: ${item['quantity']})',
                                      style: const TextStyle(fontSize: 12),
                                    ))
                                    .toList(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Amount
                          Text(
                            'Total: ₱${totalAmount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Action Buttons
                          if (status == 'pending')
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () => _updateOrderStatus(
                                      order['id'],
                                      'processing',
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.orange,
                                    ),
                                    child: const Text('Mark Processing'),
                                  ),
                                ),
                              ],
                            )
                          else if (status == 'processing')
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () => _updateOrderStatus(
                                      order['id'],
                                      'shipped',
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blue,
                                    ),
                                    child: const Text('Mark Shipped'),
                                  ),
                                ),
                              ],
                            )
                          else if (status == 'shipped')
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.purple.shade50,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'Shipped - Waiting for buyer to confirm delivery',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.purple,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            )
                          else
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'Order Delivered',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'shipped':
        return Colors.purple;
      case 'delivered':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
