import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:agrimarket/models/product.dart';

class FavoriteProvider with ChangeNotifier {
  // القائمة التي تحتوي على المنتجات المفضلة
  List<Product> _favoriteProducts = [];

  // Getter للوصول إلى القائمة من خارج الكلاس
  List<Product> get favoriteProducts => _favoriteProducts;

  // مفتاح التخزين في SharedPreferences
  static const String _favoritesKey = 'favorites';

  // تحميل المنتجات المفضلة من SharedPreferences
  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    List<String>? favorites = prefs.getStringList(_favoritesKey);

    if (favorites == null) {
      _favoriteProducts = [];
    } else {
      _favoriteProducts =
          favorites.map((item) => Product.fromJson(jsonDecode(item))).toList();
    }

    notifyListeners(); // تحديث الواجهة بعد تحميل البيانات
  }

  // إضافة منتج إلى المفضلة
  Future<void> addFavorite(Product product) async {
    final prefs = await SharedPreferences.getInstance();
    List<String>? favorites = prefs.getStringList(_favoritesKey) ?? [];

    // تحويل المنتج إلى JSON
    String productJson = jsonEncode(product.toJson());

    // التحقق من عدم وجود المنتج مسبقاً في المفضلة
    if (!favorites.any(
      (item) => jsonDecode(item)['product_id'] == product.productId,
    )) {
      favorites.add(productJson);
      await prefs.setStringList(_favoritesKey, favorites);

      // تحديث القائمة بعد الإضافة
      await loadFavorites();
    }
  }

  // إزالة منتج من المفضلة
  Future<void> removeFavorite(int productId) async {
    final prefs = await SharedPreferences.getInstance();
    List<String>? favorites = prefs.getStringList(_favoritesKey);

    if (favorites != null) {
      // إزالة المنتج من القائمة
      favorites.removeWhere(
        (item) => jsonDecode(item)['product_id'] == productId,
      );
      await prefs.setStringList(_favoritesKey, favorites);

      // تحديث القائمة بعد الإزالة
      await loadFavorites();
    }
  }

  // حذف جميع المنتجات من المفضلة
  Future<void> clearFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_favoritesKey); // حذف جميع البيانات
    _favoriteProducts = []; // إعادة تهيئة القائمة
    notifyListeners(); // إشعار المستمعين بالتحديث
  }

  // التحقق مما إذا كان المنتج مفضلاً
  Future<bool> isFavorite(int productId) async {
    final prefs = await SharedPreferences.getInstance();
    List<String>? favorites = prefs.getStringList(_favoritesKey);

    if (favorites == null) {
      return false;
    }

    // التحقق من وجود المنتج في القائمة
    return favorites.any((item) => jsonDecode(item)['product_id'] == productId);
  }

  // دالة للتحقق مما إذا كانت المنتجات الأساسية متوفرة
  bool areProductsAvailable() {
    // التحقق مما إذا كانت جميع المنتجات تحتوي على صور (أو بيانات أخرى ضرورية)
    return _favoriteProducts.every(
      (product) => product.productImages.isNotEmpty,
    );
  }
}
