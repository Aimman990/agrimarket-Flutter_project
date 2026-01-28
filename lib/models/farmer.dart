import 'dart:convert'; // تأكد من استيراد هذه المكتبة

class Farmer {
  final int farmerId;
  final String farmerName;
  final String farmerPhone;
  final String email;
  final String farmName;
  final String farmRegistry; // رقم تسجيل المزرعة
  final List<String>? proofImages; // صور الإثبات (قائمة من الصور، اختياري)
  final String location;
  final String status; // حالة المزارع
  final String paymentDetails;
  final int roleId; // معرف الدور

  Farmer({
    required this.farmerId,
    required this.farmerName,
    required this.farmerPhone,
    required this.email,
    required this.farmName,
    required this.farmRegistry,
    this.proofImages, // جعل الحقل اختياريًا
    required this.location,
    required this.status,
    required this.paymentDetails,
    required this.roleId,
  });

  factory Farmer.fromJson(Map<String, dynamic> json) {
    // الوصول إلى الكائن "farmer" أولاً
    final farmerData = json['farmer'];

    if (farmerData == null) {
      throw Exception('Invalid farmer data');
    }

    return Farmer(
      farmerId: farmerData['farmer_id'] ?? 0,
      farmerName: farmerData['farmer_name'] ?? 'بدون اسم',
      farmerPhone: farmerData['farmer_phone'] ?? 'غير متوفر',
      email: farmerData['email'] ?? 'غير متوفر',
      farmName: farmerData['farm_name'] ?? 'غير متوفر',
      farmRegistry: farmerData['farm_registry'] ?? 'غير متوفر',
      proofImages:
          farmerData['proof_images'] != null
              ? List<String>.from(farmerData['proof_images'])
              : null,
      location: farmerData['location'] ?? 'غير متوفر',
      status: farmerData['status'] ?? 'غير متوفر',
      paymentDetails: farmerData['payment_details'] ?? 'غير متوفر',
      roleId: farmerData['role_id'] ?? 0,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'farmer_id': farmerId,
      'farmer_name': farmerName,
      'farmer_phone': farmerPhone,
      'email': email,
      'farm_name': farmName,
      'farm_registry': farmRegistry,
      'proof_images': proofImages,
      'location': location,
      'status': status,
      'payment_details': paymentDetails,
      'role_id': roleId,
    };
  }
}
