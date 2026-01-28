// controllers/product_controller.dart
import 'dart:convert';
import 'package:agrimarket/views/constants/api_constants.dart';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import 'package:shared_preferences/shared_preferences.dart'; // إضافة هذه المكتبة للتعامل مع SharedPreferences

class ProductController {
  final baseUrl = '${ApiConstants.ApiUrl}/products'; // المسار الخاص بالصفحة

  // جلب جميع المنتجات
  Future<List<Product>> fetchProducts() async {
    // استرداد التوكن من SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('user_token');

    // التحقق من وجود التوكن
    if (token == null) {
      throw Exception('Token is missing. Please login again.');
    }

    // إرسال الطلب مع الرؤوس
    final response = await http.get(
      Uri.parse(baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token', // إضافة التوكن هنا
      },
    );

    // التحقق من حالة الاستجابة
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Product.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load products');
    }
  }

  // جلب المنتجات المتعلقة بفئة معينة
  Future<List<Product>> fetchProductsByCategory(int categoryId) async {
    // استرداد التوكن من SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('user_token');

    // التحقق من وجود التوكن
    if (token == null) {
      throw Exception('Token is missing. Please login again.');
    }

    // إرسال الطلب مع الرؤوس
    final response = await http.get(
      Uri.parse(
        '$baseUrl?category_id=$categoryId',
      ), // تعديل المسار لإضافة معرف الفئة
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token', // إضافة التوكن هنا
      },
    );

    // التحقق من حالة الاستجابة
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Product.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load products');
    }
  }
}
