// import 'package:agrimarket/services/api_service.dart';

// class OrderService {
//   List<Order> _cartItems = [];

//   List<Order> get cartItems => _cartItems;

//   void addToCart(Order order) {
//     // Check if product already exists in cart
//     final existingIndex = _cartItems.indexWhere(
//       (item) => item.product?.productId == order.product?.productId,
//     );
    
//     if (existingIndex >= 0) {
//       // Update quantity if exists
//       _cartItems[existingIndex].quantity += order.quantity;
//       _cartItems[existingIndex].totalAmount = 
//           _cartItems[existingIndex].product!.price * _cartItems[existingIndex].quantity;
//     } else {
//       // Add new order to cart
//       _cartItems.add(order);
//     }
//   }

//   void removeFromCart(Order order) {
//     _cartItems.removeWhere(
//       (item) => item.product?.productId == order.product?.productId,
//     );
//   }

//   void updateQuantity(Order order, int newQuantity) {
//     final index = _cartItems.indexWhere(
//       (item) => item.product?.productId == order.product?.productId,
//     );
    
//     if (index >= 0) {
//       _cartItems[index].quantity = newQuantity;
//       _cartItems[index].totalAmount = 
//           _cartItems[index].product!.price * newQuantity;
//     }
//   }

//   Future<void> confirmOrders() async {
//     try {
//       for (var order in _cartItems) {
//         await ApiService().createOrder(order);
//       }
//       _cartItems.clear();
//     } catch (e) {
//       throw Exception('Failed to confirm orders: $e');
//     }
//   }
// }