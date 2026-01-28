// // views/farmer_list_page.dart
// import 'package:agrimarket/controllers/farmer_controller.dart';
// import 'package:agrimarket/model/farmer_model.dart';
// import 'package:agrimarket/views/login/farmers/login_farmer_screen.dart';
// import 'package:flutter/material.dart';

// import 'edit_farmer_page.dart';
// import 'farmer_detail_page.dart';

// void main() {
//   runApp(FarmersApp());
// }

// class FarmersApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Farmers Registration',
//       theme: ThemeData(
//         primarySwatch: Colors.green,
//       ),
//       home: FarmerListPage(), // استخدم FarmerListPage لعرض قائمة المزارعين
//     );
//   }
// }

// class FarmerListPage extends StatefulWidget {
//   @override
//   _FarmerListPageState createState() => _FarmerListPageState();
// }

// class _FarmerListPageState extends State<FarmerListPage> {
//   late Future<List<Farmer>> futureFarmers;
//   final FarmerController controller = FarmerController();

//   @override
//   void initState() {
//     super.initState();
//     futureFarmers = controller.fetchFarmers();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Farmers List'),
//         actions: [
//           ElevatedButton(
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => FarmerForm()),
//                 );
//               },
//               child: Text("data"))
//         ],
//       ),
//       body: FutureBuilder<List<Farmer>>(
//         future: futureFarmers,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return Center(child: CircularProgressIndicator());
//           } else if (snapshot.hasError) {
//             return Center(child: Text('Error: ${snapshot.error}'));
//           } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
//             return Center(child: Text('No farmers found.'));
//           }

//           List<Farmer> farmers = snapshot.data!;
//           return ListView.builder(
//             itemCount: farmers.length,
//             itemBuilder: (context, index) {
//               return ListTile(
//                 leading: farmers[index].proofImages.isNotEmpty
//                     ? Image.network(
//                         'http://localhost:8000/images/${farmers[index].proofImages[0]}',
//                         width: 50,
//                         height: 50,
//                         fit: BoxFit.cover,
//                       )
//                     : null,
//                 title: Text(farmers[index].farmerName),
//                 subtitle: Text(farmers[index].farmerPhone),
//                 trailing: Row(
//                   mainAxisSize: MainAxisSize.min, // لضبط حجم الصف
//                   children: [
//                     IconButton(
//                       icon: Icon(Icons.edit),
//                       onPressed: () {
//                         // إضافة وظيفة التعديل هنا
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) => EditFarmerPage(
//                                 farmer: farmers[index]), // صفحة التعديل
//                           ),
//                         );
//                       },
//                     ),
//                     IconButton(
//                       icon: Icon(Icons.delete),
//                       onPressed: () {
//                         showDialog(
//                           context: context,
//                           builder: (BuildContext context) {
//                             return AlertDialog(
//                               title: Text('تأكيد الحذف'),
//                               content: Text(
//                                   'هل أنت متأكد أنك تريد حذف ${farmers[index].farmerName}؟'),
//                               actions: [
//                                 TextButton(
//                                   child: Text('لا'),
//                                   onPressed: () {
//                                     Navigator.of(context).pop(); // إغلاق الحوار
//                                   },
//                                 ),
//                                 TextButton(
//                                   child: Text('نعم'),
//                                   onPressed: () async {
//                                     try {
//                                       await FarmerController().deleteFarmer(
//                                           farmers[index]
//                                               .farmerId); // حذف المزارع
//                                       setState(() {
//                                         farmers.removeAt(
//                                             index); // تحديث القائمة بعد الحذف
//                                       });
//                                       ScaffoldMessenger.of(context)
//                                           .showSnackBar(
//                                         SnackBar(
//                                             content:
//                                                 Text('تم حذف المزارع بنجاح')),
//                                       );
//                                     } catch (e) {
//                                       print('Error: $e');
//                                       ScaffoldMessenger.of(context)
//                                           .showSnackBar(
//                                         SnackBar(
//                                             content:
//                                                 Text('فشل في حذف المزارع: $e')),
//                                       );
//                                     }
//                                     Navigator.of(context).pop(); // إغلاق الحوار
//                                   },
//                                 ),
//                               ],
//                             );
//                           },
//                         );
//                       },
//                     ),
//                   ],
//                 ),
//                 onTap: () {
//                   print('Farmer Role ID: ${farmers[index].roleId}');

//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) =>
//                           FarmerDetailPage(farmer: farmers[index]),
//                     ),
//                   );
//                 },
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }
