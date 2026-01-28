import 'package:agrimarket/views/constants/colors.dart';
import 'package:agrimarket/views/constants/sizes.dart';
import 'package:agrimarket/views/widgets/custom_widget/ctext.dart';
import 'package:flutter/material.dart';

class CustomMessage {
  static OverlayEntry? _currentOverlay;

  static void show(
    BuildContext context, {
    required String message,
    Color? color,
    double? fontSize,
    Duration? duration, // إضافة معلمة المدة الاختيارية
  }) {
    // إعداد لون الخلفية الافتراضي
    color ??= TColors.primary;

    // إعداد حجم الخط الافتراضي
    fontSize ??= TSizes.fontSizeLg;

    // إعداد المدة الافتراضية (1 ثانية)
    duration ??= Duration(seconds: 2);

    // إنشاء OverlayEntry
    OverlayEntry overlayEntry = OverlayEntry(
      builder:
          (context) => Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Material(
                type: MaterialType.transparency,
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 15, horizontal: 30),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: CustomText(
                    title: message,
                    size: fontSize,
                    color: TColors.white,
                  ),
                ),
              ),
            ),
          ),
    );

    // إضافة OverlayEntry إلى Overlay
    Overlay.of(context)?.insert(overlayEntry);

    // إزالة OverlayEntry بعد المدة المحددة
    Future.delayed(duration, () {
      overlayEntry.remove();
    });
  }

  // دالة جديدة لعرض مؤشر التحميل
  static void showLoading(
    BuildContext context, {
    String message = 'جاري التحميل...',
    Color? backgroundColor,
    Color? progressColor,
  }) {
    _removePreviousOverlay(); // إزالة أي رسائل سابقة

    backgroundColor ??= Colors.black.withOpacity(0.7);
    progressColor ??= TColors.primary;

    _currentOverlay = OverlayEntry(
      builder:
          (context) => Center(
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(progressColor!),
                  ),
                  SizedBox(height: 16),
                  Text(
                    message,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: TSizes.fontSizeMd,
                    ),
                  ),
                ],
              ),
            ),
          ),
    );

    Overlay.of(context)?.insert(_currentOverlay!);
  }

  // دالة مساعدة لإزالة الرسائل السابقة
  static void _removePreviousOverlay() {
    if (_currentOverlay != null) {
      _currentOverlay?.remove();
      _currentOverlay = null;
    }
  }

  // دالة لإغلاق أي رسالة مفتوحة
  static void hide() {
    _removePreviousOverlay();
  }
}

// مثال على كيفية الاستدعاء:
// CustomMessage.show(
//   context,
//   message: 'هذه رسالة مؤقتة',
//   color: Colors.blue,
//   fontSize: 18.0,
//   duration: Duration(seconds: 3), // يمكنك تخصيص المدة هنا
// );
