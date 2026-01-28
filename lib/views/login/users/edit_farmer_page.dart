// import 'package:flutter/material.dart';
// import 'package:agrimarket/model/farmer_model.dart';
// import '../../../controllers/farmer_controller.dart';

// class EditFarmerPage extends StatefulWidget {
//   final Farmer farmer;

//   EditFarmerPage({required this.farmer});

//   @override
//   _EditFarmerPageState createState() => _EditFarmerPageState();
// }

// class _EditFarmerPageState extends State<EditFarmerPage> {
//   final _formKey = GlobalKey<FormState>();
//   late String? farmerName;
//   late String? farmerPhone;
//   late String? username;
//   late String? farmName;
//   late String? farmRegistry;
//   late int? selectedRoleId; // استخدام roleId بدلاً من role
//   final List<Map<String, dynamic>> roles = [
//     {'id': 1, 'name': 'Farmer'},
//     {'id': 2, 'name': 'User'}
//   ];

//   @override
//   void initState() {
//     super.initState();
//     farmerName = widget.farmer.farmerName;
//     farmerPhone = widget.farmer.farmerPhone;
//     username = widget.farmer.username;
//     farmName = widget.farmer.farmName;
//     farmRegistry = widget.farmer.farmRegistry;
//     selectedRoleId = widget.farmer.roleId; // تعيين roleId الحالي
//   }

//   Future<void> _updateFarmer() async {
//     if (_formKey.currentState!.validate()) {
//       _formKey.currentState!.save();
//       try {
//         await FarmerController().updateFarmer(
//           widget.farmer.farmerId,
//           farmerName,
//           farmerPhone,
//           username,
//           farmName,
//           farmRegistry,
//           selectedRoleId,
//         );
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('تم تحديث المزارع بنجاح')),
//         );
//         Navigator.pop(context);
//       } catch (e) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('فشل في تحديث المزارع: $e')),
//         );
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('تعديل المزارع'),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               TextFormField(
//                 initialValue: farmerName,
//                 decoration: InputDecoration(labelText: 'اسم المزارع (اختياري)'),
//                 onSaved: (value) {
//                   farmerName = value;
//                 },
//               ),
//               TextFormField(
//                 initialValue: farmerPhone,
//                 decoration: InputDecoration(labelText: 'رقم الهاتف (اختياري)'),
//                 onSaved: (value) {
//                   farmerPhone = value;
//                 },
//               ),
//               TextFormField(
//                 initialValue: username,
//                 decoration:
//                     InputDecoration(labelText: 'اسم المستخدم (اختياري)'),
//                 onSaved: (value) {
//                   username = value;
//                 },
//               ),
//               TextFormField(
//                 initialValue: farmName,
//                 decoration: InputDecoration(labelText: 'اسم المزرعة (اختياري)'),
//                 onSaved: (value) {
//                   farmName = value;
//                 },
//               ),
//               TextFormField(
//                 initialValue: farmRegistry,
//                 decoration:
//                     InputDecoration(labelText: 'رقم تسجيل المزرعة (اختياري)'),
//                 onSaved: (value) {
//                   farmRegistry = value;
//                 },
//               ),
//               SizedBox(height: 20),
//               DropdownButtonFormField<int>(
//                 value: selectedRoleId,
//                 decoration: InputDecoration(labelText: 'الدور (اختياري)'),
//                 items: roles.map<DropdownMenuItem<int>>((role) {
//                   return DropdownMenuItem<int>(
//                     value: role['id'],
//                     child: Text(role['name']),
//                   );
//                 }).toList(),
//                 onChanged: (value) {
//                   setState(() {
//                     selectedRoleId = value; // تحديث roleId المحدد
//                   });
//                 },
//               ),
//               SizedBox(height: 20),
//               ElevatedButton(
//                 onPressed: _updateFarmer,
//                 child: Text('تحديث'),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
