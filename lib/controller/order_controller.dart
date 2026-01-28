import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:agrimarket/models/order.dart';
import 'package:agrimarket/views/cart/widget/shared_preferences_helper.dart';
import 'package:agrimarket/views/constants/api_constants.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart'; // إضافة هذه المكتبة للتعامل مع SharedPreferences

class OrderController {
  final String _baseUrl = '${ApiConstants.ApiUrl}/orders';

  // دالة لإنشاء طلب جديد
  Future<bool> createOrder(Order order) async {
    try {
      // استرداد التوكن من SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('user_token');

      // التحقق من وجود التوكن
      if (token == null) {
        throw Exception('Token is missing. Please login again.');
      }

      // إرسال الطلب مع الرؤوس
      final response = await http
          .post(
            Uri.parse(_baseUrl),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token', // إضافة التوكن هنا
            },
            body: jsonEncode({
              'customer_id': order.customerId,
              'farmer_id': order.farmerId,
              'product_id': order.productId,
              'quantity': order.quantity,
              'total_amount': order.totalAmount,
              'payment_method': order.paymentMethod,
              'status': order.status,
            }),
          )
          .timeout(Duration(seconds: 10));

      return response.statusCode == 201;
    } catch (e) {
      throw Exception('فشل إرسال الطلب: ${e.toString()}');
    }
  }

  // دالة تحديث طلب
  Future<bool> updateOrder(Order order) async {
    try {
      // 1. التحقق من وجود orderId
      if (order.orderId! <= 0) {
        throw Exception('رقم الطلب غير صالح');
      }

      // 2. تسجيل محاولة التحديث
      print('جاري تحديث الطلب رقم ${order.orderId}');

      // استرداد التوكن من SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('user_token');

      // التحقق من وجود التوكن
      if (token == null) {
        throw Exception('Token is missing. Please login again.');
      }

      // 3. إرسال طلب التحديث مع الرؤوس
      final response = await http
          .put(
            Uri.parse('$_baseUrl/${order.orderId}'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token', // إضافة التوكن هنا
            },
            body: jsonEncode({
              'quantity': order.quantity,
              'total_amount': order.totalAmount,
              'payment_method': order.paymentMethod,
              'status': order.status,
              'notes': order.notes,
            }),
          )
          .timeout(Duration(seconds: 10));

      // 4. معالجة الاستجابة
      if (response.statusCode == 200) {
        print('تم تحديث الطلب بنجاح');
        return true;
      } else {
        final errorResponse = jsonDecode(response.body);
        final errorMessage = errorResponse['message'] ?? 'فشل في تحديث الطلب';
        throw Exception('$errorMessage (كود الحالة: ${response.statusCode})');
      }
    } on SocketException {
      throw Exception('لا يوجد اتصال بالإنترنت');
    } on TimeoutException {
      throw Exception('انتهت مهلة الاتصال بالسيرفر');
    } catch (e) {
      throw Exception('حدث خطأ أثناء التحديث: ${e.toString()}');
    }
  }
}
