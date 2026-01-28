// models/customer.dart
import 'dart:convert';

class Customer {
  final int customerId;
  final String customerName;
  final String phone;
  final String email;
  final String location;
  final int roleId;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Customer({
    required this.customerId,
    required this.customerName,
    required this.phone,
    required this.email,
    required this.location,
    required this.roleId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      customerId: json['customer_id'] ?? 0,
      customerName: json['customer_name'] ?? 'بدون اسم',
      phone: json['phone'] ?? 'غير متوفر',
      email: json['email'] ?? 'غير متوفر',
      location: json['location'] ?? 'غير متوفر',
      roleId: json['role_id'] ?? 0,
      status: json['status'] ?? 'pending',
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toString()),
      updatedAt: DateTime.parse(json['updated_at'] ?? DateTime.now().toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customer_id': customerId,
      'customer_name': customerName,
      'phone': phone,
      'email': email,
      'location': location,
      'role_id': roleId,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}