import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'add_product_screen.dart';
import 'edit_product_screen.dart';

class SellerProductsScreen extends StatefulWidget {
  const SellerProductsScreen({super.key});

  @override
  State<SellerProductsScreen> createState() => _SellerProductsScreenState();
}

class _SellerProductsScreenState extends State<SellerProductsScreen> {
  late Future<List<Map<String, dynamic>>> _sellerProducts;

  @override
  void initState() {
    super.initState();
    _sellerProducts = _fetchSellerProducts();
  }

  Future<List<Map<String, dynamic>>> _fetchSellerProducts() async {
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

      final response = await ApiService.getProducts();
      
      if (response['success']) {
        final allProducts = List<Map<String, dynamic>>.from(response['data'] ?? []);
        print('📦 Total products from API: ${allProducts.length}');
        
        // Print first product details to debug
        if (allProducts.isNotEmpty) {
          print('📦 Sample product: ${allProducts[0]}');
        }
        
        // Filter to show only products from this seller (compare numeric seller_id)
        final sellerProducts = allProducts
            .where((p) {
              final productSellerId = int.tryParse(p['seller_id']?.toString() ?? '0') ?? 0;
              final stock = int.tryParse(p['stock_quantity']?.toString() ?? '0') ?? 0;
              print('Product: ${p['name']}, seller_id: $productSellerId, stock: $stock, comparing to: $sellerId');
              return productSellerId == sellerId;
            })
            .toList();
        
        print('✅ Seller products found: ${sellerProducts.length}');
        return sellerProducts;
      }
      
      print('❌ API call failed');
      return [];
    } catch (e) {
      print('❌ Error fetching seller products: $e');
      return [];
    }
  }

  void _refreshProducts() {
    setState(() {
      _sellerProducts = _fetchSellerProducts();
    });
  }

  Widget _buildProductImage(dynamic product) {
    // Try to load local image from 'image' field (for sample products)
    if (product['image'] != null && product['image'].toString().startsWith('assets/')) {
      return Image.asset(
        product['image'],
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(
          Icons.image_not_supported,
          color: AppTheme.textSecondaryColor,
        ),
      );
    }
    
    // Check 'image_url' field - could be local asset or network URL
    if (product['image_url'] != null) {
      final imageUrl = product['image_url'].toString();
      
      // If it's a local asset path (from database), load as asset
      if (imageUrl.startsWith('assets/')) {
        return Image.asset(
          imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.image_not_supported,
            color: AppTheme.textSecondaryColor,
          ),
        );
      }
      
      // Otherwise, treat as network URL
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: Colors.grey[200],
          child: const Icon(
            Icons.image_not_supported,
            color: AppTheme.textSecondaryColor,
          ),
        ),
      );
    }
    
    // If no image found
    return const Icon(
      Icons.image_not_supported,
      color: AppTheme.textSecondaryColor,
    );
  }

  void _deleteProduct(int productId) async {
    print('🗑️ Delete button pressed for product ID: $productId (type: ${productId.runtimeType})');
    
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        print('🗑️ Showing delete confirmation dialog');
        return AlertDialog(
          title: const Text('Delete Product'),
          content: const Text('Are you sure you want to delete this product?'),
          actions: [
            TextButton(
              onPressed: () {
                print('🗑️ User clicked Cancel');
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                print('🗑️ User clicked Delete');
                Navigator.pop(context, true);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    print('🗑️ Dialog result: $confirm');

    if (confirm != true) {
      print('🗑️ Delete cancelled by user');
      return;
    }

    try {
      print('🗑️ Calling deleteProduct API for ID: $productId');
      final response = await ApiService.deleteProduct(productId);
      
      print('🗑️ Delete response: $response');
      
      if (mounted) {
        if (response['success']) {
          print('✅ Product deleted successfully');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response['message'] ?? 'Product deleted'),
              backgroundColor: Colors.green,
            ),
          );
          _refreshProducts();
        } else {
          print('❌ Delete failed: ${response['message']}');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${response['message']}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Delete exception: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Products'),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _sellerProducts,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.inventory_2, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('No products yet'),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: () async {
                      final user = FirebaseAuth.instance.currentUser;
                      if (user != null) {
                        // Get seller ID from user info
                        final userResponse = await ApiService.getUserByFirebaseUID(
                          firebaseUid: user.uid,
                        );
                        
                        if (userResponse['success']) {
                          final sellerId = userResponse['data']['id'];
                          if (mounted) {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddProductScreen(sellerId: sellerId),
                              ),
                            );
                            _refreshProducts();
                          }
                        }
                      }
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add Your First Product'),
                  ),
                ],
              ),
            );
          }

          final products = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ...products.map((product) {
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
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Product Image
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: Colors.grey.shade200,
                              ),
                              child: _buildProductImage(product),
                            ),
                            const SizedBox(width: 12),
                            // Product Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product['name'] ?? 'Unknown',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '₱${(product['price'] ?? 0).toString()}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.primaryColor,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Builder(
                                    builder: (context) {
                                      final stock = int.tryParse(product['stock_quantity']?.toString() ?? '0') ?? 0;
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: stock > 0
                                              ? Colors.green.shade100
                                              : Colors.red.shade100,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          'Stock: $stock',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: stock > 0
                                                ? Colors.green
                                                : Colors.red,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Action Buttons
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  // Navigate to edit product
                                  final user = FirebaseAuth.instance.currentUser;
                                  if (user != null) {
                                    final userResponse = await ApiService.getUserByFirebaseUID(
                                      firebaseUid: user.uid,
                                    );
                                    
                                    if (userResponse['success'] && mounted) {
                                      final sellerId = userResponse['data']['id'];
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => EditProductScreen(
                                            product: product,
                                            sellerId: sellerId,
                                          ),
                                        ),
                                      );
                                      _refreshProducts();
                                    }
                                  }
                                },
                                icon: const Icon(Icons.edit),
                                label: const Text('Edit'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  final productId = product['id'] is int 
                                    ? product['id'] 
                                    : int.parse(product['id'].toString());
                                  _deleteProduct(productId);
                                },
                                icon: const Icon(Icons.delete),
                                label: const Text('Delete'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red,
                                ),
                              ),
                            ),
                          ],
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
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final user = FirebaseAuth.instance.currentUser;
          if (user != null) {
            // Get seller ID from user info
            final userResponse = await ApiService.getUserByFirebaseUID(
              firebaseUid: user.uid,
            );
            
            if (userResponse['success']) {
              final sellerId = userResponse['data']['id'];
              if (mounted) {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddProductScreen(sellerId: sellerId),
                  ),
                );
                _refreshProducts();
              }
            }
          }
        },
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add),
      ),
    );
  }
}
