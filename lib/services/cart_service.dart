
import 'package:flutter/material.dart';

class CartItem {
  final Map<String, dynamic> product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  double get price {
    return double.tryParse(
          product['price']?.toString() ?? '0',
        ) ??
        0;
  }

  double get subtotal => price * quantity;

  String get name => product['name']?.toString() ?? 'Produk ORELLA';

  String get image => product['image_url']?.toString() ?? '';
}

class CartService extends ChangeNotifier {
  CartService._();

  static final CartService instance = CartService._();

  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get totalItems {
    return _items.fold(0, (total, item) => total + item.quantity);
  }

  double get totalPrice {
    return _items.fold(0, (total, item) => total + item.subtotal);
  }

  void addToCart(Map<String, dynamic> product) {
    final productId = product['id'];

    final index = _items.indexWhere(
      (item) => item.product['id'] == productId,
    );

    if (index >= 0) {
      _items[index].quantity++;
    } else {
      _items.add(CartItem(product: product));
    }

    notifyListeners();
  }

  void increaseQuantity(CartItem item) {
    item.quantity++;
    notifyListeners();
  }

  void decreaseQuantity(CartItem item) {
    if (item.quantity > 1) {
      item.quantity--;
    } else {
      _items.remove(item);
    }

    notifyListeners();
  }

  void removeItem(CartItem item) {
    _items.remove(item);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
