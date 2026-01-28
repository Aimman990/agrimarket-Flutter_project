// import 'dart:convert';
// import 'package:flutter/services.dart';

// class SearchHelper {
//   static Future<List<String>> loadSearchHistory() async {
//     try {
//       // قم بتخزين سجل البحث في ملف JSON محلي
//       final String jsonString = await rootBundle.loadString('assets/search_history.json');
//       final List<dynamic> data = json.decode(jsonString);
//       return data.cast<String>();
//     } catch (e) {
//       return []; // إرجاع قائمة فارغة إذا لم يتم العثور على الملف
//     }
//   }

//   static Future<void> saveSearchHistory(List<String> searchHistory) async {
//     // حفظ سجل البحث في ملف JSON محلي
//     final String jsonString = json.encode(searchHistory);
//     // يمكنك استخدام SharedPreferences أو أي طريقة أخرى لتخزين البيانات
//     print('Saving search history: $jsonString');
//   }
// }