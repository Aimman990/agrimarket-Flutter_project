// import 'package:agrimarket/model/farmer_model.dart';
// import 'package:flutter/material.dart';

// class FarmerDetailPage extends StatelessWidget {
//   final Farmer farmer;

//   FarmerDetailPage({required this.farmer});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(farmer.farmerName),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text('اسم المزارع: ${farmer.farmerName}',
//                 style: TextStyle(fontSize: 20)),
//             Text('رقم الهاتف: ${farmer.farmerPhone}',
//                 style: TextStyle(fontSize: 16)),
//             Text('اسم المستخدم: ${farmer.username}',
//                 style: TextStyle(fontSize: 16)),
//             Text('اسم المزرعة: ${farmer.farmName}',
//                 style: TextStyle(fontSize: 16)),
//             Text('رقم تسجيل المزرعة: ${farmer.farmRegistry}',
//                 style: TextStyle(fontSize: 16)),
//             SizedBox(height: 16),
//             // عرض role_id إذا كان موجودًا
//             if (farmer.roleId != null)
//               Text('Role ID: ${farmer.roleId}', style: TextStyle(fontSize: 16)),
//             SizedBox(height: 16),
//             Text('صور المزرعة:', style: TextStyle(fontSize: 20)),
//             // عرض الصور
//             Expanded(
//               child: ListView.builder(
//                 itemCount: farmer.proofImages.length,
//                 itemBuilder: (context, index) {
//                   return Padding(
//                     padding: const EdgeInsets.symmetric(vertical: 8.0),
//                     child: Image.network(
//                         'http://localhost:8000/images/${farmer.proofImages[index]}'), // تأكد من تعديل الرابط بناءً على مسار الصور
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
