import 'package:agrimarket/views/constants/colors.dart';
import 'package:agrimarket/views/constants/sizes.dart';
import 'package:agrimarket/views/widgets/custom_widget/cicons.dart';
import 'package:agrimarket/views/widgets/custom_widget/ctext.dart';
import 'package:flutter/material.dart';

// تعريف enum لوضع الأيقونة
enum IconPosition {
  start, // الأيقونة في البداية (اليمين في حالة RTL)
  end, // الأيقونة في النهاية (اليسار في حالة RTL)
}

class CustomButtonDetailes extends StatelessWidget {
  final double height;
  final double width;
  final String text;
  final IconData icon;
  final Color bakcolor;
  final VoidCallback? onPressed; // أصبحت nullable لدعم حالة التعطيل
  final Color textColor;
  final double textSize;
  final Color iconColor;
  final double iconSize;
  final IconPosition iconPosition; // خاصية جديدة لوضع الأيقونة
  final bool enabled; // خاصية جديدة لتعطيل الزر

  const CustomButtonDetailes({
    Key? key,
    this.height = 70.0,
    this.width = 180.0,
    required this.text,
    required this.icon,
    required this.onPressed,
    this.bakcolor = TColors.primary,
    this.textColor = Colors.white,
    this.textSize = TSizes.fontSizeX,
    this.iconColor = Colors.white,
    this.iconSize = TSizes.iconMd + 4,
    this.iconPosition = IconPosition.end, // قيمة افتراضية: الأيقونة في النهاية
    this.enabled = true, // قيمة افتراضية: الزر مفعل
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: width,
      child: ElevatedButton(
        onPressed:
            enabled ? onPressed : null, // تعطيل الزر إذا كانت enabled = false
        style: ElevatedButton.styleFrom(
          backgroundColor:
              enabled
                  ? bakcolor
                  : Colors.grey, // تغيير اللون إذا كان الزر معطلًا
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32.0),
          ),
        ),
        child: _buildButtonContent(),
      ),
    );
  }

  // دالة مساعدة لبناء محتوى الزر حسب وضع الأيقونة
  Widget _buildButtonContent() {
    final children = [
      CustomText(
        title: text,
        size: textSize,
        color:
            enabled
                ? textColor
                : Colors.grey, // تغيير لون النص إذا كان الزر معطلًا
      ),
      CustomIcon(
        icon: icon,
        size: iconSize,
        color:
            enabled
                ? iconColor
                : Colors.grey, // تغيير لون الأيقونة إذا كان الزر معطلًا
      ),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children:
          iconPosition == IconPosition.end
              ? children
              : children.reversed.toList(),
    );
  }
}
