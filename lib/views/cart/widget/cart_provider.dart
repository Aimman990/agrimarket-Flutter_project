import 'package:agrimarket/models/order.dart';
import 'package:agrimarket/views/cart/widget/shared_preferences_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/material.dart';

class CartProvider with ChangeNotifier {
  List<Map<String, dynamic>> _cartItems = [];

  List<Map<String, dynamic>> get cartItems => _cartItems;

  double get totalAmount {
    return _cartItems.fold(
      0.0,
      (sum, item) => sum + (item['totalAmount'] ?? 0),
    );
  }

  int get itemCount => _cartItems.length;

  Future<void> loadCartItems() async {
    final cartItems = await SharedPreferencesHelper.getCartItems();
    _cartItems = cartItems;
    notifyListeners();
  }

  void addToCart(Map<String, dynamic> newItem) {
    final existingIndex = _cartItems.indexWhere(
      (item) =>
          item['productId'] == newItem['productId'] &&
          item['customerId'] == newItem['customerId'],
    );

    if (existingIndex >= 0) {
      // تحديث الكمية إذا كان المنتج موجودًا بالفعل
      _cartItems[existingIndex]['quantity'] += newItem['quantity'];
      _cartItems[existingIndex]['totalAmount'] =
          newItem['price'] * _cartItems[existingIndex]['quantity'];
    } else {
      // إضافة منتج جديد
      _cartItems.add(newItem);
    }

    SharedPreferencesHelper.saveCartItems(_cartItems);
    notifyListeners();
  }

  // تحديث معرف الطلب (orderId)
  void updateOrderId(int index, int newOrderId) {
    if (index >= _cartItems.length) return;

    _cartItems[index] = {..._cartItems[index], 'orderId': newOrderId};
    notifyListeners(); // إشعار التطبيق بالتغيير
    SharedPreferencesHelper.saveCartItems(_cartItems); // حفظ البيانات محليًا
  }

  void updateTotalAmount(int index, double newTotalAmount) {
    if (index >= 0 && index < _cartItems.length) {
      _cartItems[index]['totalAmount'] = newTotalAmount;
      notifyListeners(); // Notify listeners to update the UI
    }
  }

  void removeFromCart(int index) {
    _cartItems.removeAt(index);
    SharedPreferencesHelper.saveCartItems(_cartItems);
    notifyListeners();
  }

  void updateQuantity(int index, int newQuantity) {
    if (newQuantity < 1) return;
    _cartItems[index]['quantity'] = newQuantity;
    _cartItems[index]['totalAmount'] = _cartItems[index]['price'] * newQuantity;
    SharedPreferencesHelper.saveCartItems(_cartItems);
    notifyListeners();
  }

  void clearCart() {
    _cartItems.clear();
    SharedPreferencesHelper.clearCart();
    notifyListeners();
  }
}
