// controllers/farmer_controller.dart
import 'dart:convert';
import 'dart:io';
import 'package:agrimarket/views/constants/api_constants.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../models/farmer.dart';
import 'package:shared_preferences/shared_preferences.dart'; // إضافة هذه المكتبة للتعامل مع SharedPreferences

class FarmerController {
  final baseUrl =
      '${ApiConstants.ApiUrl}/farmers'; // إضافة المسار الخاص بالصفحة

  // جلب جميع المزارعين
  Future<List<Farmer>> fetchFarmers() async {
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
        return data.map((json) => Farmer.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load farmers');
      }
    } catch (e) {
      throw Exception('Error fetching farmers: ${e.toString()}');
    }
  }

  Future<Farmer> fetchFarmerById(int farmerId) async {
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
        Uri.parse('$baseUrl/$farmerId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // إضافة التوكن هنا
        },
      );

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        try {
          final Map<String, dynamic> data = json.decode(response.body);
          print('Farmer Data: $data'); // طباعة البيانات للتحقق

          // التحقق من وجود الحقل "farmer"
          if (data.containsKey('farmer') && data['farmer'] is Map) {
            return Farmer.fromJson(data);
          } else {
            throw Exception('Invalid farmer data structure');
          }
        } catch (e) {
          print('Error parsing farmer data: $e');
          throw Exception('Failed to parse farmer data');
        }
      } else {
        throw Exception('Failed to load farmer');
      }
    } catch (e) {
      throw Exception('Error fetching farmer by ID: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> registerFarmer({
    required String farmerName,
    required String farmerPhone,
    required String email,
    required String password,
    required String farmName,
    required String farmRegistry,
    required String location,
    required List<File> proofImages,
    String paymentDetails = '',
  }) async {
    try {
      // إنشاء طلب متعدد الأجزاء (لرفع الملفات)
      var request = http.MultipartRequest('POST', Uri.parse(baseUrl));

      // إضافة الحقول النصية
      request.fields.addAll({
        'farmer_name': farmerName,
        'farmer_phone': farmerPhone,
        'email': email,
        'password': password,
        'farm_name': farmName,
        'farm_registry': farmRegistry,
        'location': location,
        'payment_details': paymentDetails,
        'status': 'pending',
      });

      // إضافة الصور
      for (var image in proofImages) {
        var extension = image.path.split('.').last.toLowerCase();
        request.files.add(
          await http.MultipartFile.fromPath(
            'proof_images[]',
            image.path,
            contentType: MediaType('image', extension),
          ),
        );
      }

      // إرسال الطلب
      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var jsonResponse = json.decode(responseData);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': jsonResponse['message'] ?? 'تم التسجيل بنجاح',
        };
      } else {
        return {
          'success': false,
          'message': jsonResponse['message'] ?? 'حدث خطأ أثناء التسجيل',
          'errors': jsonResponse['error'] ?? {},
          'statusCode': response.statusCode,
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'حدث خطأ في الاتصال بالخادم: $e'};
    }
  }
}
