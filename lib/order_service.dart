import 'dart:convert';
import 'package:http/http.dart' as http;
import 'order.dart';

class OrderService {
  static const String baseUrl = 'http://10.0.2.2:8000/api'; // للمحاكي

  Future<Order> createOrder({
    required String token,
    required String customerName,
    required String phone,
    required String address,
    required String city,
    required String country,
    required String state,
    required String zipCode,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/orders/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'customer_name': customerName,
        'phone': phone,
        'address': '$address, $city, $state, $country, $zipCode',
        'email': '',
        'note': '',
      }),
    );

    if (response.statusCode == 201) {
      return Order.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('فشل في إنشاء الطلب: ${response.body}');
    }
  }

  Future<List<Order>> getOrders({
    required String token,
  }) async {
    final response = await http.get(
      Uri.parse('$baseUrl/orders/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Order.fromJson(json)).toList();
    } else {
      throw Exception('فشل في جلب الطلبات: ${response.body}');
    }
  }
}