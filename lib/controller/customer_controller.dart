// controllers/customer_controller.dart
import 'dart:convert';
import 'package:agrimarket/views/constants/api_constants.dart';
import 'package:http/http.dart' as http;
import '../models/customer.dart';
import 'package:shared_preferences/shared_preferences.dart'; // إضافة هذه المكتبة للتعامل مع SharedPreferences

class CustomerController {
  final baseUrl =
      '${ApiConstants.ApiUrl}/customers'; // إضافة المسار الخاص بالصفحة

  // جلب جميع العملاء
  Future<List<Customer>> fetchCustomers() async {
    try {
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

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Customer.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load customers');
      }
    } catch (e) {
      throw Exception('Error fetching customers: ${e.toString()}');
    }
  }

  // جلب عميل بواسطة الـ ID
  Future<Customer> fetchCustomerById(int customerId) async {
    try {
      // استرداد التوكن من SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('user_token');

      // التحقق من وجود التوكن
      if (token == null) {
        throw Exception('Token is missing. Please login again.');
      }

      // إرسال الطلب مع الرؤوس
      final response = await http.get(
        Uri.parse('$baseUrl/$customerId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // إضافة التوكن هنا
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return Customer.fromJson(data);
      } else {
        throw Exception('Failed to load customer with ID: $customerId');
      }
    } catch (e) {
      throw Exception('Error fetching customer by ID: ${e.toString()}');
    }
  }

  // تسجيل عميل جديد
  Future<Map<String, dynamic>> registerCustomer({
    required String customerName,
    required String phone,
    required String email,
    required String password,
    required String location,
  }) async {
    try {
      // استرداد التوكن من SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('user_token');

      // التحقق من وجود التوكن
      if (token == null) {
        throw Exception('Token is missing. Please login again.');
      }

      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // إضافة التوكن هنا
        },
        body: json.encode({
          'customer_name': customerName,
          'phone': phone,
          'email': email,
          'password': password,
          'location': location,
        }),
      );

      // محاولة تحليل الاستجابة بطرق مختلفة
      dynamic responseData;
      try {
        responseData = json.decode(response.body);
      } catch (e) {
        // إذا فشل تحليل JSON، نعتبر أن التسجيل نجح إذا كان statusCode 200 أو 201
        if (response.statusCode == 200 || response.statusCode == 201) {
          return {'success': true, 'message': 'تم التسجيل بنجاح'};
        } else {
          return {'success': false, 'message': 'استجابة غير متوقعة من السيرفر'};
        }
      }

      // إذا كانت الاستجابة تحتوي على customer_id مباشرة
      if (responseData is Map && responseData.containsKey('customer_id')) {
        return {
          'success': true,
          'message': 'تم التسجيل بنجاح',
          'customer': responseData,
        };
      }
      // أي حالة أخرى تعتبر نجاح إذا كان statusCode 200 أو 201
      else if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'message': 'تم التسجيل بنجاح'};
      }
      // حالة الفشل
      else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'حدث خطأ أثناء التسجيل',
          'statusCode': response.statusCode,
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'حدث خطأ في الاتصال بالخادم: ${e.toString()}',
      };
    }
  }

  Future<Customer> updateCustomer({
    required int customerId,
    required String customerName,
    required String phone,
    required String email,
    required String location,
  }) async {
    try {
      // استرداد التوكن من SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('user_token');

      // التحقق من وجود التوكن
      if (token == null) {
        throw Exception('Token is missing. Please login again.');
      }

      final response = await http.put(
        Uri.parse('$baseUrl/$customerId'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token', // إضافة التوكن هنا
        },
        body: json.encode({
          'customer_name': customerName,
          'phone': phone,
          'email': email,
          'location': location,
        }),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return Customer.fromJson(responseData);
      } else if (response.statusCode == 409) {
        throw Exception('البريد الإلكتروني مستخدم بالفعل');
      } else {
        throw Exception(
          responseData['message'] ??
              'فشل في تحديث البيانات: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error updating customer: ${e.toString()}');
    }
  }

  // حذف العميل
  Future<Map<String, dynamic>> deleteCustomer(int customerId) async {
    try {
      // استرداد التوكن من SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('user_token');

      // التحقق من وجود التوكن
      if (token == null) {
        throw Exception('Token is missing. Please login again.');
      }

      final response = await http.delete(
        Uri.parse('$baseUrl/$customerId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // إضافة التوكن هنا
        },
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return {
          'success': true,
          'message': responseData['message'] ?? 'تم حذف العميل بنجاح',
        };
      } else {
        final responseData = json.decode(response.body);
        return {
          'success': false,
          'message': responseData['message'] ?? 'حدث خطأ أثناء الحذف',
          'statusCode': response.statusCode,
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'حدث خطأ في الاتصال بالخادم: $e'};
    }
  }
}
