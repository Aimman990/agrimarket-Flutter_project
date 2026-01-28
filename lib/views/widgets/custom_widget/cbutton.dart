import 'package:agrimarket/views/constants/colors.dart';
import 'package:agrimarket/views/constants/sizes.dart';
import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String title;
  final Color? color; // لون خلفية الزر
  final Gradient? gradient; // التدرج اللوني للزر
  final Color? textColor; // لون النص
  final double? width; // عرض الزر
  final double? height; // ارتفاع الزر
  final double? fontsize; // حجم الخط
  final double? elevation; // الارتفاع (ظل الزر)
  final double? borderRadius; // نصف قطر الزوايا
  final Function()? onPressed; // دالة الضغط على الزر

  CustomButton({
    Key? key,
    required this.title,
    this.color,
    this.gradient, // إضافة خاصية التدرج اللوني
    this.textColor,
    this.width,
    this.height,
    this.fontsize,
    this.elevation,
    this.borderRadius,
    this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      splashColor: Colors.transparent, // تعطيل تأثير الضغط
      highlightColor: Colors.transparent, // تعطيل تأثير الإضاءة
      child: Container(
        width: width,
        height: height ?? 60,
        decoration: BoxDecoration(
          gradient: gradient, // استخدام التدرج اللوني هنا
          color:
              gradient == null
                  ? color ?? TColors.primary
                  : null, // إذا لم يكن هناك تدرج، استخدم اللون العادي
          borderRadius: BorderRadius.circular(
            borderRadius ?? 32,
          ), // نصف قطر الزوايا
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: elevation ?? 5,
              offset: Offset(0, (elevation ?? 5) / 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: textColor ?? Colors.white, // لون النص
              fontSize: fontsize ?? TSizes.fontSizeMd, // حجم الخط
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
