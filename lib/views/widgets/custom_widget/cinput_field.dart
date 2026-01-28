import 'package:agrimarket/views/constants/colors.dart';
import 'package:agrimarket/views/constants/sizes.dart';
import 'package:agrimarket/views/widgets/custom_widget/cicons.dart';
import 'package:flutter/material.dart';

class CustomInputField extends StatelessWidget {
  final String labelText;
  final IconData icon;
  final TextEditingController controller;
  final double width;
  final double height;
  final TextInputType? keyboardType;
  final int? maxLength;
  final int? maxLines;
  final String? Function(String?)? validator;
  final String? hintText; // إضافة معلمة جديدة للـ hintText

  const CustomInputField({
    Key? key,
    required this.labelText,
    required this.icon,
    required this.controller,
    required this.width,
    required this.height,
    this.keyboardType,
    this.maxLength,
    this.maxLines = 1,
    this.validator,
    this.hintText = '', // القيمة الافتراضية هي سلسلة فارغة
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLength: maxLength,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          // الحدود الافتراضية (عندما لا يكون الحقل نشطًا)
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(32),
            borderSide: BorderSide(color: TColors.primary),
          ),

          // الحدود عند التركيز على الحقل
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(32),
            borderSide: BorderSide(
              color: TColors.primary,
              width: 2,
            ), // لون وسماكة مختلفين
          ),

          // الحدود في حالة وجود خطأ
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(32),
            borderSide: BorderSide(color: TColors.error),
          ),

          // الحدود في حالة وجود خطأ والتركيز على الحقل
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(32),
            borderSide: BorderSide(color: TColors.error, width: 2),
          ),

          suffixIcon: CustomIcon(icon: icon, color: TColors.primary),
          labelText: labelText,
          labelStyle: const TextStyle(
            color: TColors.primary,
            fontFamily: 'ar',
            fontSize: TSizes.fontSizeMd,
          ),
          hintText: hintText, // استخدام hintText هنا
          hintStyle: const TextStyle(
            color: Color.fromARGB(71, 52, 64, 53), // لون النص التلميحي
            fontSize: TSizes.fontSizeMd,
          ),
          counterText: '', // لإخفاء عداد الأحرف إذا كان maxLength موجوداً
        ),
      ),
    );
  }
}
