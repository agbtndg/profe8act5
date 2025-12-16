import '../data/sample_products.dart';

class LocalProductService {
  /// Get sample products with local asset images
  static List<Map<String, dynamic>> getSampleProducts() {
    return sampleProducts;
  }

  /// Get product by ID
  static Map<String, dynamic>? getProductById(String id) {
    try {
      return sampleProducts.firstWhere((p) => p['id'] == id);
    } catch (e) {
      return null;
    }
  }

  /// Get products by category
  static List<Map<String, dynamic>> getProductsByCategory(String category) {
    return sampleProducts
        .where((p) => p['category'] == category)
        .toList();
  }

  /// Get all categories
  static List<String> getCategories() {
    final Set<String> categories = {};
    for (final product in sampleProducts) {
      if (product['category'] != null) {
        categories.add(product['category'].toString());
      }
    }
    return categories.toList();
  }

  /// Convert sample product to API response format
  static Map<String, dynamic> convertToApiFormat(Map<String, dynamic> product) {
    return {
      'id': product['id'],
      'name': product['name'],
      'description': product['description'],
      'price': product['price'],
      'image': product['image'], // Local asset path
      'image_url': product['image'], // Also for compatibility
      'category_id': product['id'].hashCode % 10, // Dummy category ID
      'stock_quantity': product['stock'],
      'seller_id': 1,
      'created_at': DateTime.now().toString(),
      'rating': product['rating'],
      'reviews': product['reviews'],
    };
  }
}
