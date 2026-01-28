import 'package:agrimarket/views/constants/colors.dart';
import 'package:flutter/material.dart';

class CustomModalBottomSheet {
  static void show(
    BuildContext context, {
    required String title,
    required Widget content,
  }) {
    showModalBottomSheet(
      useSafeArea: true,
      context: context,
      isScrollControlled: true, // يسمح بالتمرير عند فتح لوحة المفاتيح
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (BuildContext context) {
        return Directionality(
          textDirection: TextDirection.rtl, // اتجاه النص RTL
          child: Padding(
            padding:
                MediaQuery.of(context).viewInsets, // تكييف مع لوحة المفاتيح
            child: Container(
              padding: EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                // إضافة ScrollView للسماح بالتمرير
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // مؤشر في الأعلى (Top Button Indicator)
                    Container(
                      margin: EdgeInsets.symmetric(vertical: 8.0),
                      width: 60,
                      height: 5,
                      decoration: BoxDecoration(
                        color: TColors.primary,
                        borderRadius: BorderRadius.circular(2.5),
                      ),
                    ),
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween, // توزيع العناصر
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 20.0),
                            child: Text(
                              title,
                              textAlign: TextAlign.right, // العنوان على اليمين
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close),
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: 15), // إضافة مساحة بين العنوان والمحتوى
                    content, // المحتوى الممرر من الدالة
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// طريقة الاستدعاء
// CustomModalBottomSheet.show(
//   context,
//   title: 'عنوان إجباري',
//   content: Column(
//     children: [
//       Text("هذا هو المحتوى داخل الـ Modal Bottom Sheet"),
//       SizedBox(height: 20),
//       Text("يمكنك إضافة المزيد من العناصر هنا."),
//     ],
//   ),
// );
