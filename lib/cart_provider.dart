import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'cart_item.dart';

class CartProvider with ChangeNotifier {
  List<CartItem> _cartItems = [];
  Set<int> _favorites = {};

  List<CartItem> get cartItems => _cartItems;
  Set<int> get favorites => _favorites;

  Future<void> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final cartData = prefs.getString('cart_items');
    if (cartData != null) {
      // يفترض تحميل السلة من الـ API بدلاً من المحلي
      // هنا نستخدم shared_preferences كبديل مؤقت
    }
  }

  void addToCart(CartItem item) {
    _cartItems.add(item);
    notifyListeners();
  }

  void removeFromCart(int productId) {
    _cartItems.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  void toggleFavorite(int productId) {
    if (_favorites.contains(productId)) {
      _favorites.remove(productId);
    } else {
      _favorites.add(productId);
    }
    notifyListeners();
    _saveFavorites();
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', _favorites.map((id) => id.toString()).toList());
  }

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favoriteData = prefs.getStringList('favorites');
    if (favoriteData != null) {
      _favorites = favoriteData.map((id) => int.parse(id)).toSet();
      notifyListeners();
    }
  }
}