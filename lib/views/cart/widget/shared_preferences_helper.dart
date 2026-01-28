import 'package:agrimarket/models/order.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class SharedPreferencesHelper {
  static const String _cartKey = 'cart_items';

  // حفظ العناصر في السلة
  static Future<void> saveCartItems(List<Map<String, dynamic>> items) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = jsonEncode(items); // تحويل القائمة إلى JSON
    await prefs.setString(_cartKey, jsonList);
  }

  // استرجاع العناصر من السلة
  static Future<List<Map<String, dynamic>>> getCartItems() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_cartKey);
    if (jsonString != null) {
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => Map<String, dynamic>.from(json)).toList();
    }
    return [];
  }

  // مسح جميع العناصر من السلة
  static Future<void> clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cartKey);
  }
}
