import 'dart:convert';
import 'package:http/http.dart' as http;
import 'cart_item.dart';

class CartService {
  static const String baseUrl = 'http://10.0.2.2:8000/api'; // للمحاكي

  Future<void> addToCart({
    required String token,
    required int productId,
    int quantity = 1,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/cart/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'product_id': productId,
        'quantity': quantity,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('فشل في إضافة المنتج إلى السلة: ${response.body}');
    }
  }

  Future<List<CartItem>> getCartItems(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/cart/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => CartItem.fromJson(json)).toList();
    } else {
      throw Exception('فشل في جلب عناصر السلة: ${response.body}');
    }
  }

  Future<void> removeFromCart({
    required String token,
    required int productId,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/cart/$productId/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 204) {
      throw Exception('فشل في إزالة المنتج من السلة: ${response.body}');
    }
  }
}