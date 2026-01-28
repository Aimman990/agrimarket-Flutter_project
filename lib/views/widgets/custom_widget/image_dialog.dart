import 'package:agrimarket/views/constants/colors.dart';
import 'package:agrimarket/views/constants/sizes.dart';
import 'package:agrimarket/views/widgets/custom_widget/ctext.dart';
import 'package:flutter/material.dart';

class ImageDialog extends StatelessWidget {
  final String image; // رابط الصورة

  const ImageDialog({Key? key, required this.image}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent, // خلفية شفافة
      insetPadding: EdgeInsets.all(10), // تباعد صغير حول الحوار
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
        ),
        padding: EdgeInsets.all(20),
        width: double.maxFinite, // أخذ العرض الكامل
        height: 500, // أخذ الارتفاع الكامل
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: InteractiveViewer(
                boundaryMargin: EdgeInsets.all(
                  double.infinity,
                ), // السماح بالتحرك خارج الحدود
                minScale: 0.5, // أقل نسبة تكبير
                maxScale: 10.0, // أكبر نسبة تكبير
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(32),
                  child: Image.network(
                    image,
                    fit: BoxFit.contain, // ضبط الصورة لتتناسب مع الحاوية
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),
            Center(
              child: TextButton(
                onPressed: () {
                  Navigator.of(
                    context,
                  ).pop(); // إغلاق الحوار عند الضغط على الزر
                },
                child: CustomText(
                  title: "إغلاق",
                  color: TColors.primary,
                  size: TSizes.fontSizeLg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
