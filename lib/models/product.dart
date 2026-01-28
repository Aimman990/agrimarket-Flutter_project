import 'dart:convert'; // تأكد من استيراد هذه المكتبة

class Product {
  final int productId;
  final String productName;
  final double price;
  final String? description;
  final int quantity;
  final List<String> productImages; // تأكد من أن هذا الحقل هو List<String>
  final int farmerId;
  final int categoryId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    required this.productId,
    required this.productName,
    required this.price,
    this.description,
    required this.quantity,
    required this.productImages,
    required this.farmerId,
    required this.categoryId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      productId: json['product_id'],
      productName: json['product_name'] ?? 'بدون اسم',
      price: double.parse(json['price'] ?? '0.0'),
      description: json['description'],
      quantity: json['quantity'] ?? 0,
      productImages: List<String>.from(
        jsonDecode(json['product_images'] ?? '[]').map((image) {
          // إذا كانت الصورة تحتوي بالفعل على الرابط الأساسي، لا تضيفه مرة أخرى
          if (image.startsWith('http://') || image.startsWith('https://')) {
            return image;
          } else {
            return 'http://127.0.0.1:8000/images/products/$image';
          }
        }).toList(),
      ),
      farmerId: json['farmer_id'],
      categoryId: json['category_id'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'product_name': productName,
      'price': price.toString(), // تحويل double إلى String
      'description': description,
      'quantity': quantity,
      'product_images': jsonEncode(productImages), // لا تضيف الرابط الأساسي هنا
      'farmer_id': farmerId,
      'category_id': categoryId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // دالة لتحديد ما إذا كان المنتج جديدًا
  bool get isNew {
    final now = DateTime.now();
    final difference = now.difference(createdAt).inHours;
    return difference <= 24; // المنتج جديد إذا كان عمره أقل من أو يساوي 24 ساعة
  }
}
