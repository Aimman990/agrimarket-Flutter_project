// import 'package:agrimarket/views/constants/colors.dart';
// import 'package:agrimarket/views/constants/sizes.dart';
// import 'package:flutter/material.dart';

// class MyCategoryCard extends StatelessWidget {
//   final String categoryName;
//   final VoidCallback onTap;
//   final bool isSelected; // حالة التحديد

//   const MyCategoryCard({
//     super.key,
//     required this.categoryName,
//     required this.onTap,
//     required this.isSelected, // إضافة حالة التحديد
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         margin: const EdgeInsets.only(right: 5),
//         padding: const EdgeInsets.symmetric(
//             vertical: 6, horizontal: 20), // تعديل الارتفاع
//         decoration: BoxDecoration(
//           color: isSelected
//               ? TColors.primary
//               : Colors.white, // تحديد اللون بناءً على حالة التحديد
//           borderRadius:
//               BorderRadius.circular(TSizes.borderRaduisLg), // جعل الحواف أقوى
//           border: Border.all(
//             color: isSelected
//                 ? Colors.transparent
//                 : Colors.black, // حواف سوداء إذا لم يتم تحديدها
//             width: 1,
//           ),
//         ),
//         child: Center(
//           // استخدام Center لضمان محاذاة النص في المنتصف
//           child: Text(
//             categoryName,
//             style: TextStyle(
//               color: isSelected
//                   ? Colors.white
//                   : Colors.black, // تغيير اللون بناءً على حالة التحديد
//               fontSize: 12,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
