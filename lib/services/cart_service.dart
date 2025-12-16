class CartItem {
  final int id;
  final String name;
  final String description;
  final String price;
  final String imageUrl;
  int quantity;
  final int sellerId;

  CartItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.quantity,
    required this.sellerId,
  });

  double get totalPrice {
    final price = double.tryParse(this.price) ?? 0.0;
    return price * quantity;
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'description': description,
    'price': price,
    'image_url': imageUrl,
    'quantity': quantity,
    'seller_id': sellerId,
  };
}

class CartService {
  static final CartService _instance = CartService._internal();
  final List<CartItem> _items = [];

  CartService._internal();

  factory CartService() {
    return _instance;
  }

  List<CartItem> get items => _items;

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice {
    return _items.fold(0.0, (sum, item) {
      final price = double.tryParse(item.price) ?? 0;
      return sum + (price * item.quantity);
    });
  }

  void addItem(CartItem item) {
    // Check if item already exists in cart
    final existingIndex = _items.indexWhere((cartItem) => cartItem.id == item.id);
    
    if (existingIndex >= 0) {
      // Item already in cart, increase quantity
      _items[existingIndex].quantity += item.quantity;
    } else {
      // New item, add to cart
      _items.add(item);
    }
  }

  void removeItem(int productId) {
    _items.removeWhere((item) => item.id == productId);
  }

  void updateQuantity(int productId, int quantity) {
    final index = _items.indexWhere((item) => item.id == productId);
    if (index >= 0) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index].quantity = quantity;
      }
    }
  }

  void clearCart() {
    _items.clear();
  }

  bool isEmpty() => _items.isEmpty;

  int getItemQuantity(int productId) {
    final item = _items.firstWhere(
      (item) => item.id == productId,
      orElse: () => CartItem(
        id: -1,
        name: '',
        description: '',
        price: '0',
        imageUrl: '',
        quantity: 0,
        sellerId: -1,
      ),
    );
    return item.id == -1 ? 0 : item.quantity;
  }
}
