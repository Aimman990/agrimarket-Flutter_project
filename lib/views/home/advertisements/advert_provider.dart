import 'dart:convert';
import 'package:agrimarket/views/constants/api_constants.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart'; // إضافة هذه المكتبة للتعامل مع SharedPreferences

class AdvertisementProvider with ChangeNotifier {
  List<Map<String, dynamic>> _advertisements = [];
  bool _isLoading = true;

  List<Map<String, dynamic>> get advertisements => _advertisements;
  bool get isLoading => _isLoading;

  Future<void> fetchAdvertisements() async {
    _isLoading = true;
    notifyListeners();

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
        Uri.parse('${ApiConstants.ApiUrl}/advertisements'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // إضافة التوكن هنا
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _advertisements =
            data
                .map(
                  (ad) => {
                    'advert_id': ad['advert_id'],
                    'name': ad['name'],
                    'description': ad['description'],
                    'image': '${ApiConstants.ApiWeb}/${ad['image']}',
                    'start_date': ad['start_date'],
                    'end_date': ad['end_date'],
                    'status': ad['status'],
                  },
                )
                .toList();
      } else {
        throw Exception('Failed to load advertisements');
      }
    } catch (e) {
      print('Error fetching advertisements: $e');
    }

    _isLoading = false;
    notifyListeners();
  }
}
