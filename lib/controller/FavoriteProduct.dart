// // lib/models/favorite_product.dart

// class FavoriteProduct {
//   final String productName;
//   final double price;
//   final String image;

//   FavoriteProduct({
//     required this.productName,
//     required this.price,
//     required this.image,
//   });

//   // تحويل الكائن إلى Map لتخزينه في SharedPreferences
//   Map<String, dynamic> toMap() {
//     return {
//       'productName': productName,
//       'price': price,
//       'image': image,
//     };
//   }

//   // إنشاء كائن من Map
//   factory FavoriteProduct.fromMap(Map<String, dynamic> map) {
//     return FavoriteProduct(
//       productName: map['productName'],
//       price: map['price'],
//       image: map['image'],
//     );
//   }
// }
