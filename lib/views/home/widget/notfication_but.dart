import 'package:agrimarket/views/constants/colors.dart';
import 'package:agrimarket/views/constants/sizes.dart';
import 'package:flutter/material.dart';

class MyNotificationButton extends StatelessWidget {
  const MyNotificationButton({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // هنا يمكنك إضافة وظيفة التفعيل عند الضغط على الزر
        print("Notification button pressed!");
      },
      child: Container(
        height: 40, // ارتفاع مناسب
        width: 40, // عرض مناسب
        decoration: BoxDecoration(
          color: TColors.primary, // لون الخلفية الدائرية
          shape: BoxShape.circle, // شكل دائري
        ),
        child: Icon(
          Icons.notifications, // أيقونة الإشعارات
          color: TColors.white, // لون الأيقونة
          size: 36, // حجم الأيقونة
        ),
      ),
    );
  }
}
