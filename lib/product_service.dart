import 'dart:convert';
import 'package:http/http.dart' as http;
import 'product.dart';

class ProductService {
  static const String baseUrl = 'http://10.0.2.2:8000/api'; // للمحاكي

  Future<List<Product>> getProducts({
    String? search,
    String? category,
    String? sort,
  }) async {
    final queryParams = <String, String>{};
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (category != null && category != 'الكل') queryParams['category'] = category;
    if (sort != null && sort != 'افتراضي') queryParams['ordering'] = sort == 'أبجدي' ? 'name' : 'price';

    final uri = Uri.parse('$baseUrl/products/').replace(queryParameters: queryParams);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Product.fromJson(json)).toList();
    } else {
      throw Exception('فشل في جلب المنتجات: ${response.body}');
    }
  }

  Future<Product> getProductDetail(int productId) async {
    final response = await http.get(Uri.parse('$baseUrl/products/$productId/'));

    if (response.statusCode == 200) {
      return Product.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('فشل في جلب تفاصيل المنتج: ${response.body}');
    }
  }
}