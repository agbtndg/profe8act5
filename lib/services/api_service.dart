import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'dart:convert';

class ApiService {
  static const String _baseUrl = 'http://192.168.1.4/ecommerce-api';
  static const Duration _timeout = Duration(seconds: 30);

  // Auth endpoints
  static Future<Map<String, dynamic>> register({
    required String firebaseUid,
    required String email,
    required String fullName,
    required String role,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth.php?action=register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'firebase_uid': firebaseUid,
          'email': email,
          'full_name': fullName,
          'role': role,
        }),
      ).timeout(_timeout);

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> login({
    required String firebaseUid,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth.php?action=login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'firebase_uid': firebaseUid,
        }),
      ).timeout(_timeout);

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getUserByFirebaseUID({
    required String firebaseUid,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth.php?action=getUserByFirebaseUID'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'firebase_uid': firebaseUid,
        }),
      ).timeout(_timeout);

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateUserProfile({
    required String firebaseUid,
    String? email,
    String? fullName,
    String? phone,
    String? address,
    String? city,
    String? state,
    String? postalCode,
    String? country,
    String? profileImageUrl,
  }) async {
    try {
      final body = <String, dynamic>{'firebase_uid': firebaseUid};
      
      if (email != null) body['email'] = email;
      if (fullName != null) body['full_name'] = fullName;
      if (phone != null) body['phone'] = phone;
      if (address != null) body['address'] = address;
      if (city != null) body['city'] = city;
      if (state != null) body['state'] = state;
      if (postalCode != null) body['postal_code'] = postalCode;
      if (country != null) body['country'] = country;
      if (profileImageUrl != null) body['profile_image_url'] = profileImageUrl;

      final response = await http.post(
        Uri.parse('$_baseUrl/auth.php?action=createOrUpdateUser'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ).timeout(_timeout);

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Products endpoints
  static Future<Map<String, dynamic>> getAllProducts() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/products.php?action=getAll'),
      ).timeout(_timeout);

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getProductById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/products.php?action=getById&id=$id'),
      ).timeout(_timeout);

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getProductsByCategory(int categoryId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/products.php?action=getByCategory&category_id=$categoryId'),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getProductsBySeller(int sellerId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/products.php?action=getBySeller&seller_id=$sellerId'),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> searchProducts(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/products.php?action=search&query=$query'),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> createProduct({
    required int sellerId,
    int? categoryId,
    required String name,
    String? description,
    required double price,
    required int stockQuantity,
    String? imageUrl,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/products.php?action=create'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'seller_id': sellerId,
          'category_id': categoryId,
          'name': name,
          'description': description,
          'price': price,
          'stock_quantity': stockQuantity,
          'image_url': imageUrl,
        }),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateProduct({
    required int productId,
    int? categoryId,
    String? name,
    String? description,
    double? price,
    int? stockQuantity,
    String? imageUrl,
  }) async {
    try {
      final body = <String, dynamic>{'id': productId};
      
      if (categoryId != null) body['category_id'] = categoryId;
      if (name != null) body['name'] = name;
      if (description != null) body['description'] = description;
      if (price != null) body['price'] = price;
      if (stockQuantity != null) body['stock_quantity'] = stockQuantity;
      if (imageUrl != null) body['image_url'] = imageUrl;

      final response = await http.put(
        Uri.parse('$_baseUrl/products.php?action=update'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> deleteProduct(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/products.php?action=delete&id=$id'),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Categories endpoints
  static Future<Map<String, dynamic>> getAllCategories() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/categories.php?action=getAll'),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getCategoryById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/categories.php?action=getById&id=$id'),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Cart endpoints
  static Future<Map<String, dynamic>> getCart(int buyerId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/cart.php?action=getCart&buyer_id=$buyerId'),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> addToCart({
    required int buyerId,
    required int productId,
    required int quantity,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/cart.php?action=addToCart'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'buyer_id': buyerId,
          'product_id': productId,
          'quantity': quantity,
        }),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateCart({
    required int cartId,
    required int quantity,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/cart.php?action=updateCart'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'cart_id': cartId,
          'quantity': quantity,
        }),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> removeFromCart(int cartId) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/cart.php?action=removeFromCart&cart_id=$cartId'),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> clearCart(int buyerId) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/cart.php?action=clearCart&buyer_id=$buyerId'),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Orders endpoints
  static Future<Map<String, dynamic>> getBuyerOrders(int buyerId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/orders.php?action=getByBuyer&buyer_id=$buyerId'),
      ).timeout(_timeout);

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getSellerOrders(int sellerId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/orders.php?action=getBySeller&seller_id=$sellerId'),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getOrderById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/orders.php?action=getById&id=$id'),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> createOrder({
    required int buyerId,
    required int sellerId,
    required double totalAmount,
    required List<Map<String, dynamic>> items,
    String? shippingAddress,
    String? shippingCity,
    String? shippingState,
    String? shippingPostalCode,
    String? shippingCountry,
    String? paymentMethod,
  }) async {
    try {
      final body = jsonEncode({
        'buyer_id': buyerId,
        'seller_id': sellerId,
        'total_amount': totalAmount,
        'items': items,
        'shipping_address': shippingAddress,
        'shipping_city': shippingCity,
        'shipping_state': shippingState,
        'shipping_postal_code': shippingPostalCode,
        'shipping_country': shippingCountry,
        'payment_method': paymentMethod,
      });
      
      debugPrint('Creating order with body: $body');
      
      final response = await http.post(
        Uri.parse('$_baseUrl/orders.php?action=create'),
        headers: {'Content-Type': 'application/json'},
        body: body,
      ).timeout(_timeout);

      debugPrint('Order response status: ${response.statusCode}');
      debugPrint('Order response body: ${response.body}');

      return jsonDecode(response.body);
    } catch (e) {
      debugPrint('Error in createOrder: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    try {
      final url = '$_baseUrl/orders.php?action=updateStatus';
      final body = jsonEncode({
        'order_id': orderId,
        'status': status,
      });
      print('🔄 Sending POST to: $url');
      print('📦 Body: $body');
      
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      print('📥 Response status: ${response.statusCode}');
      print('📥 Response body: ${response.body}');
      
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Generic methods for dashboards
  static Future<Map<String, dynamic>> getOrders() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/orders.php?action=getAll'),
      ).timeout(_timeout);

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getProducts() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/products.php?action=getAll'),
      ).timeout(_timeout);

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }
}
