class Order {
  final int? orderId;
  final int customerId;
  final int farmerId;
  final int productId;
  final DateTime orderDate;
  final int quantity;
  final double totalAmount;
  final String paymentMethod;
  final String? receiptImage;
  final String? status; // تحتفظ بـ final
  final String? notes;

  Order({
    this.orderId,
    required this.customerId,
    required this.farmerId,
    required this.productId,
    required this.orderDate,
    required this.quantity,
    required this.totalAmount,
    required this.paymentMethod,
    this.receiptImage,
    this.status,
    this.notes,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      orderId: json['order_id'],
      customerId: json['customer_id'],
      farmerId: json['farmer_id'],
      productId: json['product_id'],
      orderDate: DateTime.parse(json['order_date']),
      quantity: json['quantity'],
      totalAmount: double.parse(json['total_amount'].toString()),
      paymentMethod: json['payment_method'],
      receiptImage: json['receipt_image'],
      status: json['status'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'order_id': orderId,
      'customer_id': customerId,
      'farmer_id': farmerId,
      'product_id': productId,
      'order_date': orderDate.toIso8601String(),
      'quantity': quantity,
      'totalAmount': totalAmount,
      'payment_method': paymentMethod,
      'receipt_image': receiptImage,
      'status': status,
      'notes': notes,
    };
  }

  // إضافة طريقة copyWith
  Order copyWith({
    int? orderId,
    int? customerId,
    int? farmerId,
    int? productId,
    DateTime? orderDate,
    int? quantity,
    double? totalAmount,
    String? paymentMethod,
    String? receiptImage,
    String? status, // تحديث القيمة هنا
    String? notes,
  }) {
    return Order(
      orderId: orderId ?? this.orderId,
      customerId: customerId ?? this.customerId,
      farmerId: farmerId ?? this.farmerId,
      productId: productId ?? this.productId,
      orderDate: orderDate ?? this.orderDate,
      quantity: quantity ?? this.quantity,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      receiptImage: receiptImage ?? this.receiptImage,
      status: status ?? this.status, // تحديث القيمة هنا
      notes: notes ?? this.notes,
    );
  }
}