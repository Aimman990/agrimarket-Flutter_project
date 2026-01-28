// controllers/category_controller.dart
import 'dart:convert';
import 'package:agrimarket/views/constants/api_constants.dart';
import 'package:http/http.dart' as http;
import '../models/Category.dart';
import 'package:shared_preferences/shared_preferences.dart'; // إضافة هذه المكتبة للتعامل مع SharedPreferences

class CategoryController {
  final baseUrl = '${ApiConstants.ApiUrl}/categories'; // المسار الخاص بالصفحة

  // جلب جميع الفئات
  Future<List<Category>> fetchCategories() async {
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
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Category.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }
}
