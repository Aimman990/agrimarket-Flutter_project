import 'package:agrimarket/views/constants/colors.dart';
import 'package:agrimarket/views/constants/sizes.dart';
import 'package:agrimarket/views/widgets/custom_widget/cicons.dart';
import 'package:agrimarket/views/widgets/custom_widget/ctext.dart';
import 'package:flutter/material.dart';

class CustomCard extends StatelessWidget {
  final double height;
  final double width;
  final String title; // نص العنوان
  final String? subtitle; // نص فرعي (اختياري)
  final IconData icon;
  final Color color; // لون خلفية الكارد
  final VoidCallback onTap; // خاصية onTap مطلوبة

  // ألوان النصوص والأيقونات
  final Color titleColor;
  final Color subtitleColor;
  final Color leftIconColor;
  final Color rightIconColor;

  // أحجام النصوص والأيقونات
  final double titleSize;
  final double subtitleSize;
  final double leftIconSize;
  final double rightIconSize;

  const CustomCard({
    Key? key,
    this.height = 80.0, // قيمة افتراضية للارتفاع
    this.width = 400, // قيمة افتراضية للعرض
    required this.title, // نص العنوان
    this.subtitle, // نص فرعي (اختياري)
    required this.icon,
    required this.onTap, // إضافة onTap كخاصية مطلوبة
    this.color = TColors.white, // قيمة افتراضية للون خلفية الكارد
    this.titleColor = TColors.secondry, // لون العنوان الافتراضي
    this.subtitleColor = TColors.grey, // لون النص الفرعي الافتراضي
    this.leftIconColor = TColors.primary, // لون الأيقونة اليسرى الافتراضي
    this.rightIconColor = TColors.primary, // لون الأيقونة اليمنى الافتراضي
    this.titleSize = TSizes.fontSizeLg, // حجم العنوان الافتراضي
    this.subtitleSize = TSizes.fontSizeSm - 2, // حجم النص الفرعي الافتراضي
    this.leftIconSize = TSizes.fontSizeLg + 10, // حجم الأيقونة اليسرى الافتراضي
    this.rightIconSize =
        TSizes.fontSizeLg + 10, // حجم الأيقونة اليمنى الافتراضي
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap, // استخدام onTap
      child: Card(
        elevation: 0, // تأثير الظل
        color: color, // استخدام اللون المحدد لخلفية الكارد
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(32.0), // زاوية الكارد
        ),
        child: Container(
          height: height,
          width: width,
          child: ListTile(
            contentPadding: const EdgeInsets.all(8.0),
            title: CustomText(
              title: title,
              size: titleSize, // حجم العنوان
              color: titleColor, // لون العنوان
              weight: FontWeight.bold,
            ),
            subtitle:
                subtitle != null
                    ? CustomText(
                      title: subtitle!,
                      size: subtitleSize, // حجم النص الفرعي
                      color: subtitleColor, // لون النص الفرعي
                    )
                    : null,
            leading: CustomIcon(
              icon: icon,
              size: leftIconSize, // حجم الأيقونة اليسرى
              color: leftIconColor, // لون الأيقونة اليسرى
            ),
            trailing: Icon(
              Icons.arrow_forward_ios, // أيقونة السهم على اليمين
              size: rightIconSize, // حجم الأيقونة اليمنى
              color: rightIconColor, // لون الأيقونة اليمنى
            ),
          ),
        ),
      ),
    );
  }
}
