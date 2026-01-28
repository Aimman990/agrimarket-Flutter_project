import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../../constants/colors.dart'; // إضافة هذا السطر

// ignore: must_be_immutable
class CustomImages extends StatelessWidget {
  final String imagesPath; // مسار الصورة
  final double? width;
  final double? height;
  final bool isCircular;
  final BoxFit fit; // كيفية عرض الصورة
  final Border? border; // حدود اختيارية
  final bool showGradient; // إظهار التدرج اللوني
  final BorderRadius? borderRadius; // تخصيص الزوايا

  CustomImages({
    Key? key,
    required this.imagesPath,
    this.width,
    this.height,
    this.isCircular = false,
    this.fit = BoxFit.fill, // قيمة افتراضية
    this.border, // قيمة افتراضية لـ border
    this.showGradient = false, // إظهار التدرج اللوني بشكل افتراضي
    this.borderRadius, // تخصيص الزوايا
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    print('Image Path: $imagesPath');
    return Container(
      width: width ?? 160,
      height: height ?? 150,
      clipBehavior: Clip.antiAlias, // استخدام Clip.antiAlias
      decoration: BoxDecoration(
        border: border, // استخدام border إذا تم تمريره
        borderRadius:
            borderRadius ??
            (isCircular
                ? BorderRadius.circular(32)
                : BorderRadius.circular(32)), // قيمة افتراضية
      ),
      child: Stack(
        children: [
          // عرض الصورة
          imagesPath.startsWith('http')
              ? CachedNetworkImage(
                imageUrl: imagesPath,
                cacheManager: CacheManager(
                  Config(
                    'customCacheKey', // مفتاح خاص للتخزين المؤقت
                    stalePeriod: const Duration(
                      days: 7,
                    ), // مدة صلاحية التخزين المؤقت
                    maxNrOfCacheObjects: 100, // عدد العناصر المخزنة كحد أقصى
                  ),
                ),
                width: width ?? 160,
                height: height ?? 150,
                fit: fit,
                placeholder:
                    (context, url) => Center(
                      child: CircularProgressIndicator(color: TColors.primary),
                    ), // مؤشر تحميل أثناء تحميل الصورة
                errorWidget:
                    (context, url, error) => Image.asset(
                      'assets/images/logoo.png', // صورة افتراضية في حالة الخطأ
                      width: width ?? 160,
                      height: height ?? 150,
                      fit: fit,
                    ),
              )
              : Image.asset(
                imagesPath, // صورة محلية
                width: width ?? 160,
                height: height ?? 150,
                fit: fit,
              ),
          // إظهار التدرج اللوني إذا تم تفعيله
          if (showGradient)
            Container(
              decoration: BoxDecoration(
                borderRadius:
                    borderRadius ??
                    (isCircular
                        ? BorderRadius.circular(32)
                        : BorderRadius.circular(32)),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent, // بداية التدرج (شفاف)
                    const Color(
                      0xFF6aad41,
                    ).withOpacity(0.2), // نهاية التدرج (لون الشعار مع شفافية)
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
