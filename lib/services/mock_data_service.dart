import 'dart:convert';

/// Mock Data Service - Returns test data when network is unavailable
class MockDataService {
  // Test user data
  static Map<String, dynamic> getMockUser({required String role}) {
    return {
      'success': true,
      'user': {
        'id': 1,
        'firebase_uid': 'test_uid_123',
        'full_name': role == 'seller' ? 'Juan Seller' : 'Maria Buyer',
        'email': role == 'seller' ? 'seller@test.com' : 'buyer@test.com',
        'phone': '09171234567',
        'role': role,
        'created_at': DateTime.now().toIso8601String(),
      }
    };
  }

  // Mock products
  static Map<String, dynamic> getMockProducts() {
    return {
      'success': true,
      'products': [
        {
          'id': 1,
          'seller_id': 1,
          'category_id': 6,
          'name': 'Delicious Hotdog',
          'description': 'Fresh and tasty hotdog with premium ingredients',
          'price': '49.99',
          'stock_quantity': 25,
          'image_url': 'https://images.unsplash.com/photo-1585238341710-4b4e6784d305?w=400',
          'created_at': '2024-01-01T10:00:00',
        },
        {
          'id': 2,
          'seller_id': 1,
          'category_id': 7,
          'name': 'Spicy Chorizo',
          'description': 'Premium chorizo with authentic recipe',
          'price': '59.99',
          'stock_quantity': 15,
          'image_url': 'https://images.unsplash.com/photo-1618164436241-4473940571cd?w=400',
          'created_at': '2024-01-02T10:00:00',
        },
        {
          'id': 3,
          'seller_id': 1,
          'category_id': 8,
          'name': 'Quality Ham',
          'description': 'Imported quality ham, perfect for any meal',
          'price': '129.99',
          'stock_quantity': 8,
          'image_url': 'https://images.unsplash.com/photo-1563379091339-03b21ab4a860?w=400',
          'created_at': '2024-01-03T10:00:00',
        },
        {
          'id': 4,
          'seller_id': 1,
          'category_id': 6,
          'name': 'Classic Hotdog Combo',
          'description': 'Hotdog with deluxe toppings and sides',
          'price': '79.99',
          'stock_quantity': 30,
          'image_url': 'https://images.unsplash.com/photo-1555939594-58d7cb561ae1?w=400',
          'created_at': '2024-01-04T10:00:00',
        },
      ]
    };
  }

  // Mock categories
  static Map<String, dynamic> getMockCategories() {
    return {
      'success': true,
      'categories': [
        {
          'id': 6,
          'name': 'Hotdog',
          'description': 'Fresh and delicious hotdogs'
        },
        {
          'id': 7,
          'name': 'Chorizo',
          'description': 'Premium chorizo selections'
        },
        {
          'id': 8,
          'name': 'Ham',
          'description': 'Quality ham products'
        },
      ]
    };
  }

  // Mock orders for buyer
  static Map<String, dynamic> getMockBuyerOrders() {
    return {
      'success': true,
      'orders': [
        {
          'id': 1,
          'buyer_id': 2,
          'seller_id': 1,
          'order_number': 'ORD-20241215-001',
          'total_amount': '129.98',
          'status': 'delivered',
          'created_at': '2024-12-15T10:30:00',
          'items': [
            {
              'id': 1,
              'order_id': 1,
              'product_id': 1,
              'seller_id': 1,
              'quantity': 2,
              'price_per_unit': '49.99',
              'product_name': 'Delicious Hotdog',
              'product_image': 'https://images.unsplash.com/photo-1585238341710-4b4e6784d305?w=400',
            }
          ]
        },
        {
          'id': 2,
          'buyer_id': 2,
          'seller_id': 1,
          'order_number': 'ORD-20241214-001',
          'total_amount': '59.99',
          'status': 'shipped',
          'created_at': '2024-12-14T15:45:00',
          'items': [
            {
              'id': 2,
              'order_id': 2,
              'product_id': 2,
              'seller_id': 1,
              'quantity': 1,
              'price_per_unit': '59.99',
              'product_name': 'Spicy Chorizo',
              'product_image': 'https://images.unsplash.com/photo-1618164436241-4473940571cd?w=400',
            }
          ]
        }
      ]
    };
  }

  // Mock orders for seller
  static Map<String, dynamic> getMockSellerOrders() {
    return {
      'success': true,
      'orders': [
        {
          'id': 3,
          'buyer_id': 2,
          'seller_id': 1,
          'order_number': 'ORD-20241216-001',
          'total_amount': '229.98',
          'status': 'processing',
          'created_at': '2024-12-16T09:15:00',
          'buyer_name': 'Maria Buyer',
          'buyer_phone': '09871234567',
          'items': [
            {
              'id': 3,
              'order_id': 3,
              'product_id': 1,
              'seller_id': 1,
              'quantity': 2,
              'price_per_unit': '49.99',
              'product_name': 'Delicious Hotdog',
              'product_image': 'https://images.unsplash.com/photo-1585238341710-4b4e6784d305?w=400',
            },
            {
              'id': 4,
              'order_id': 3,
              'product_id': 3,
              'seller_id': 1,
              'quantity': 1,
              'price_per_unit': '129.99',
              'product_name': 'Quality Ham',
              'product_image': 'https://images.unsplash.com/photo-1563379091339-03b21ab4a860?w=400',
            }
          ]
        },
        {
          'id': 4,
          'buyer_id': 2,
          'seller_id': 1,
          'order_number': 'ORD-20241215-002',
          'total_amount': '79.99',
          'status': 'shipped',
          'created_at': '2024-12-15T14:20:00',
          'buyer_name': 'Maria Buyer',
          'buyer_phone': '09871234567',
          'items': [
            {
              'id': 5,
              'order_id': 4,
              'product_id': 4,
              'seller_id': 1,
              'quantity': 1,
              'price_per_unit': '79.99',
              'product_name': 'Classic Hotdog Combo',
              'product_image': 'https://images.unsplash.com/photo-1555939594-58d7cb561ae1?w=400',
            }
          ]
        }
      ]
    };
  }

  // Mock cart
  static Map<String, dynamic> getMockCart() {
    return {
      'success': true,
      'cart': [
        {
          'id': 1,
          'user_id': 2,
          'product_id': 1,
          'quantity': 2,
          'product_name': 'Delicious Hotdog',
          'price': '49.99',
          'seller_id': 1,
          'image_url': 'https://images.unsplash.com/photo-1585238341710-4b4e6784d305?w=400',
        },
        {
          'id': 2,
          'user_id': 2,
          'product_id': 2,
          'quantity': 1,
          'product_name': 'Spicy Chorizo',
          'price': '59.99',
          'seller_id': 1,
          'image_url': 'https://images.unsplash.com/photo-1618164436241-4473940571cd?w=400',
        }
      ]
    };
  }

  // Mock analytics for seller
  static Map<String, dynamic> getMockAnalytics() {
    return {
      'success': true,
      'analytics': {
        'total_sales': '8,450.50',
        'total_orders': 42,
        'total_revenue': '189,450.00',
        'monthly_revenue': '15,450.50',
        'top_product': 'Delicious Hotdog',
        'pending_orders': 3,
        'shipped_orders': 5,
        'delivered_orders': 34,
      }
    };
  }

  // Mock successful registration
  static Map<String, dynamic> getMockRegisterSuccess() {
    return {
      'success': true,
      'message': 'Registration successful! Please log in.',
      'user_id': 999,
    };
  }

  // Mock successful login
  static Map<String, dynamic> getMockLoginSuccess() {
    return {
      'success': true,
      'user': {
        'id': 2,
        'firebase_uid': 'test_uid_123',
        'full_name': 'Test User',
        'email': 'test@test.com',
        'phone': '09171234567',
        'role': 'buyer',
        'created_at': '2024-01-01T00:00:00',
      }
    };
  }

  // Mock order creation
  static Map<String, dynamic> getMockOrderCreation() {
    return {
      'success': true,
      'order_id': 100,
      'order_number': 'ORD-20241216-099',
      'message': 'Order created successfully',
    };
  }

  // Mock add to cart
  static Map<String, dynamic> getMockAddToCart() {
    return {
      'success': true,
      'message': 'Product added to cart',
      'cart_id': 999,
    };
  }

  // Mock update order status
  static Map<String, dynamic> getMockUpdateOrderStatus() {
    return {
      'success': true,
      'message': 'Order status updated successfully',
    };
  }
}
