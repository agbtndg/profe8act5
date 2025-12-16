class User {
  final int id;
  final String firebaseUid;
  final String email;
  final String fullName;
  final String role;
  final String? phone;
  final String? address;
  final String? city;
  final String? state;
  final String? postalCode;
  final String? country;
  final String? profileImageUrl;
  final DateTime createdAt;

  User({
    required this.id,
    required this.firebaseUid,
    required this.email,
    required this.fullName,
    required this.role,
    this.phone,
    this.address,
    this.city,
    this.state,
    this.postalCode,
    this.country,
    this.profileImageUrl,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: int.parse(json['id'].toString()),
      firebaseUid: json['firebase_uid'] ?? '',
      email: json['email'] ?? '',
      fullName: json['full_name'] ?? '',
      role: json['role'] ?? 'buyer',
      phone: json['phone'],
      address: json['address'],
      city: json['city'],
      state: json['state'],
      postalCode: json['postal_code'],
      country: json['country'],
      profileImageUrl: json['profile_image_url'],
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toString()),
    );
  }
}

class Product {
  final int id;
  final int sellerId;
  final int? categoryId;
  final String name;
  final String? description;
  final double price;
  final int stockQuantity;
  final String? imageUrl;
  final DateTime createdAt;

  Product({
    required this.id,
    required this.sellerId,
    this.categoryId,
    required this.name,
    this.description,
    required this.price,
    required this.stockQuantity,
    this.imageUrl,
    required this.createdAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: int.parse(json['id'].toString()),
      sellerId: int.parse(json['seller_id'].toString()),
      categoryId: json['category_id'] != null ? int.parse(json['category_id'].toString()) : null,
      name: json['name'] ?? '',
      description: json['description'],
      price: double.parse(json['price'].toString()),
      stockQuantity: int.parse(json['stock_quantity'].toString()),
      imageUrl: json['image_url'],
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toString()),
    );
  }
}

class Category {
  final int id;
  final String name;
  final String? description;
  final String? imageUrl;
  final DateTime createdAt;

  Category({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
    required this.createdAt,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      description: json['description'],
      imageUrl: json['image_url'],
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toString()),
    );
  }
}

class CartItem {
  final int id;
  final int buyerId;
  final int productId;
  final int quantity;
  final String productName;
  final double price;
  final String? imageUrl;
  final int stockQuantity;
  final int sellerId;

  CartItem({
    required this.id,
    required this.buyerId,
    required this.productId,
    required this.quantity,
    required this.productName,
    required this.price,
    this.imageUrl,
    required this.stockQuantity,
    required this.sellerId,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: int.parse(json['id'].toString()),
      buyerId: int.parse(json['buyer_id'].toString()),
      productId: int.parse(json['product_id'].toString()),
      quantity: int.parse(json['quantity'].toString()),
      productName: json['name'] ?? '',
      price: double.parse(json['price'].toString()),
      imageUrl: json['image_url'],
      stockQuantity: int.parse(json['stock_quantity'].toString()),
      sellerId: int.parse(json['seller_id'].toString()),
    );
  }

  double get total => price * quantity;
}

class Order {
  final int id;
  final int buyerId;
  final int sellerId;
  final String orderNumber;
  final String status;
  final double totalAmount;
  final String? shippingAddress;
  final String? shippingCity;
  final String? shippingState;
  final String? shippingPostalCode;
  final String? shippingCountry;
  final String? paymentMethod;
  final String? paymentStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<OrderItem>? items;

  Order({
    required this.id,
    required this.buyerId,
    required this.sellerId,
    required this.orderNumber,
    required this.status,
    required this.totalAmount,
    this.shippingAddress,
    this.shippingCity,
    this.shippingState,
    this.shippingPostalCode,
    this.shippingCountry,
    this.paymentMethod,
    this.paymentStatus,
    required this.createdAt,
    required this.updatedAt,
    this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: int.parse(json['id'].toString()),
      buyerId: int.parse(json['buyer_id'].toString()),
      sellerId: int.parse(json['seller_id'].toString()),
      orderNumber: json['order_number'] ?? '',
      status: json['status'] ?? 'pending',
      totalAmount: double.parse(json['total_amount'].toString()),
      shippingAddress: json['shipping_address'],
      shippingCity: json['shipping_city'],
      shippingState: json['shipping_state'],
      shippingPostalCode: json['shipping_postal_code'],
      shippingCountry: json['shipping_country'],
      paymentMethod: json['payment_method'],
      paymentStatus: json['payment_status'],
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toString()),
      updatedAt: DateTime.parse(json['updated_at'] ?? DateTime.now().toString()),
      items: (json['items'] as List?)?.map((item) => OrderItem.fromJson(item)).toList(),
    );
  }
}

class OrderItem {
  final int id;
  final int orderId;
  final int? productId;
  final String productName;
  final int quantity;
  final double pricePerUnit;
  final double totalPrice;

  OrderItem({
    required this.id,
    required this.orderId,
    this.productId,
    required this.productName,
    required this.quantity,
    required this.pricePerUnit,
    required this.totalPrice,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: int.parse(json['id'].toString()),
      orderId: int.parse(json['order_id'].toString()),
      productId: json['product_id'] != null ? int.parse(json['product_id'].toString()) : null,
      productName: json['product_name'] ?? '',
      quantity: int.parse(json['quantity'].toString()),
      pricePerUnit: double.parse(json['price_per_unit'].toString()),
      totalPrice: double.parse(json['total_price'].toString()),
    );
  }
}
