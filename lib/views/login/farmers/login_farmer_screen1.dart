// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart'; // إضافة مكتبة image_picker
// import 'dart:io'; // لدعم ملفات الصور
// import 'package:agrimarket/views/constants/colors.dart';
// import 'package:agrimarket/views/home/home_screen_bottNav.dart';
// import '../../widgets/custom_widget/cbutton.dart';
// import '../../widgets/custom_widget/ctext.dart';
// import '../../widgets/custom_widget/cicons.dart';
// import 'package:dotted_border/dotted_border.dart'; // إضافة مكتبة dotted_border
// import 'package:agrimarket/views/login/widgets/textfiled.dart'; // استيراد CustomTextField

// void main() {
//   runApp(FarmerRegistrationApp());
// }

// class FarmerRegistrationApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'إنشاء حساب',
//       theme: ThemeData(
//         primarySwatch: Colors.green,
//         fontFamily: 'ar', // يمكنك استخدام خط عربي مناسب هنا
//       ),
//       home: RoleSelectionScreen(),
//     );
//   }
// }

// // شاشة اختيار الدور (عميل أو مزارع)
// class RoleSelectionScreen extends StatefulWidget {
//   @override
//   _RoleSelectionScreenState createState() => _RoleSelectionScreenState();
// }

// class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
//   String? _selectedRole; // لتخزين الدور المختار (عميل أو مزارع)

//   // دالة للانتقال إلى الشاشة المناسبة بناءً على الدور
//   void _navigateToRegistrationScreen(BuildContext context) {
//     if (_selectedRole == 'farmer') {
//       Navigator.push(
//         context,
//         MaterialPageRoute(builder: (context) => FarmerRegistrationScreen()),
//       );
//     } else if (_selectedRole == 'customer') {
//       Navigator.push(
//         context,
//         MaterialPageRoute(builder: (context) => CustomerRegistrationScreen()),
//       );
//     } else {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('يرجى اختيار دور قبل المتابعة')));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: Scaffold(
//         body: SingleChildScrollView(
//           child: Stack(
//             children: [
//               // خلفية علوية ديناميكية (WaveClipper)
//               ClipPath(
//                 clipper: TopWaveClipper(),
//                 child: Container(
//                   height: 280,
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [TColors.primary, TColors.secondry],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                   ),
//                 ),
//               ),
//               // خلفية ديناميكية في الزاوية اليمنى السفلية
//               Positioned(
//                 bottom: -60,
//                 right: -100,
//                 child: Transform.rotate(
//                   angle: 3.18 / 5, // دوران الشكل بزاوية 45 درجة
//                   child: ClipPath(
//                     clipper: BottomRightWaveClipper(),
//                     child: Container(
//                       width: 400,
//                       height: 400,
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [TColors.secondry, TColors.secondry],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//               Padding(
//                 padding: const EdgeInsets.all(24.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     Center(
//                       child: Image.asset(
//                         'assets/images/logoo.png', // صورة رمزية للمزارع
//                         width: 120,
//                         height: 120,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       "مرحبًا بك في تطبيق ",
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white70,
//                       ),
//                     ),
//                     const SizedBox(height: 30),
//                     Text(
//                       "اختر دورك لإنشاء الحساب",
//                       textAlign: TextAlign.center,
//                       style: TextStyle(fontSize: 26, color: Colors.white),
//                     ),
//                     const SizedBox(height: 20),
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(15),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black12,
//                             blurRadius: 10,
//                             offset: Offset(0, 5),
//                           ),
//                         ],
//                       ),
//                       child: Column(
//                         children: [
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Radio<String>(
//                                 value: 'farmer',
//                                 groupValue: _selectedRole,
//                                 onChanged: (value) {
//                                   setState(() {
//                                     _selectedRole = value;
//                                   });
//                                 },
//                               ),
//                               Text("مزارع", style: TextStyle(fontSize: 18)),
//                               SizedBox(width: 20),
//                               Radio<String>(
//                                 value: 'customer',
//                                 groupValue: _selectedRole,
//                                 onChanged: (value) {
//                                   setState(() {
//                                     _selectedRole = value;
//                                   });
//                                 },
//                               ),
//                               Text("عميل", style: TextStyle(fontSize: 18)),
//                             ],
//                           ),
//                           const SizedBox(height: 20),
//                           CustomButton(
//                             title: "إنشاء الحساب",
//                             fontsize: 18,
//                             onPressed:
//                                 () => _navigateToRegistrationScreen(context),
//                             width: double.infinity,
//                             color: TColors.primary,
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// // شاشة إنشاء حساب المزارع
// class FarmerRegistrationScreen extends StatefulWidget {
//   @override
//   _FarmerRegistrationScreenState createState() =>
//       _FarmerRegistrationScreenState();
// }

// class _FarmerRegistrationScreenState extends State<FarmerRegistrationScreen> {
//   final List<File> _selectedImages = []; // لتخزين الصور المختارة
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _phoneController = TextEditingController();
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();

//   // دالة لاختيار الصور من الكاميرا أو المعرض
//   Future<void> _pickImage() async {
//     final ImagePicker picker = ImagePicker();
//     final pickedSource = await showModalBottomSheet<ImageSource>(
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       context: context,
//       builder: (context) {
//         return Directionality(
//           textDirection: TextDirection.rtl,
//           child: Container(
//             height: 200,
//             child: Column(
//               children: [
//                 Padding(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 16.0,
//                     vertical: 8.0,
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       IconButton(
//                         icon: Icon(Icons.close),
//                         onPressed: () => Navigator.pop(context),
//                       ),
//                       CustomText(
//                         title: 'اختر مصدر الصورة',
//                         size: 18,
//                         weight: FontWeight.bold,
//                       ),
//                       SizedBox(width: 48),
//                     ],
//                   ),
//                 ),
//                 Divider(),
//                 ListTile(
//                   leading: CustomIcon(icon: Icons.camera_alt),
//                   title: CustomText(title: 'التقاط صورة من الكاميرا'),
//                   onTap: () => Navigator.pop(context, ImageSource.camera),
//                 ),
//                 ListTile(
//                   leading: CustomIcon(icon: Icons.photo_library),
//                   title: CustomText(title: 'اختيار صور من المعرض'),
//                   onTap: () => Navigator.pop(context, ImageSource.gallery),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );

//     if (pickedSource != null) {
//       final List<XFile>? pickedFiles = await picker.pickMultiImage();
//       if (pickedFiles != null && pickedFiles.isNotEmpty) {
//         setState(() {
//           _selectedImages.addAll(pickedFiles.map((file) => File(file.path)));
//         });
//       }
//     }
//   }

//   // دالة لحذف صورة معينة
//   void _removeImage(int index) {
//     setState(() {
//       _selectedImages.removeAt(index);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: Scaffold(
//         appBar: AppBar(
//           title: Text("إنشاء حساب مزارع"),
//           backgroundColor: TColors.primary,
//         ),
//         body: SingleChildScrollView(
//           child: Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Column(
//               children: [
//                 CustomTextField(
//                   labelText: "الاسم الكامل",
//                   hintText: "ادخل اسمك الكامل",
//                   controller: _nameController,
//                   prefixIcon: Icons.person,
//                 ),
//                 const SizedBox(height: 15),
//                 CustomTextField(
//                   labelText: "رقم الهاتف",
//                   hintText: "ادخل رقم هاتفك",
//                   controller: _phoneController,
//                   prefixIcon: Icons.phone,
//                   keyboardType: TextInputType.phone,
//                 ),
//                 const SizedBox(height: 15),
//                 CustomTextField(
//                   labelText: "البريد الإلكتروني",
//                   hintText: "ادخل بريدك الإلكتروني",
//                   controller: _emailController,
//                   prefixIcon: Icons.email,
//                   keyboardType: TextInputType.emailAddress,
//                 ),
//                 const SizedBox(height: 15),
//                 CustomTextField(
//                   labelText: "كلمة المرور",
//                   hintText: "ادخل كلمة المرور",
//                   controller: _passwordController,
//                   prefixIcon: Icons.lock,
//                   obscureText: true,
//                 ),
//                 const SizedBox(height: 15),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       "صور الإثبات:",
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     DottedBorder(
//                       borderType: BorderType.RRect,
//                       radius: Radius.circular(30),
//                       strokeWidth: 2,
//                       dashPattern: [8, 4], // نمط الحدود المنقطة
//                       color: TColors.primary,
//                       child: ElevatedButton.icon(
//                         onPressed: _pickImage,
//                         icon: Icon(Icons.image, color: TColors.primary),
//                         label: Text(
//                           "اختر صور",
//                           style: TextStyle(color: TColors.primary),
//                         ),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.transparent,
//                           elevation: 0,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(30),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 10),
//                 if (_selectedImages.isNotEmpty) ...[
//                   SingleChildScrollView(
//                     scrollDirection: Axis.horizontal,
//                     child: Row(
//                       children: List.generate(_selectedImages.length, (index) {
//                         return Stack(
//                           alignment: Alignment.topRight,
//                           children: [
//                             Container(
//                               margin: const EdgeInsets.only(right: 10),
//                               width: 100,
//                               height: 100,
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(10),
//                                 image: DecorationImage(
//                                   image: FileImage(_selectedImages[index]),
//                                   fit: BoxFit.cover,
//                                 ),
//                               ),
//                             ),
//                             IconButton(
//                               onPressed: () => _removeImage(index),
//                               icon: Icon(
//                                 Icons.close,
//                                 color: Colors.red,
//                                 size: 18,
//                               ),
//                             ),
//                           ],
//                         );
//                       }),
//                     ),
//                   ),
//                 ],
//                 const SizedBox(height: 20),
//                 CustomButton(
//                   title: "إنشاء الحساب",
//                   fontsize: 18,
//                   onPressed: () {
//                     Navigator.pushReplacement(
//                       context,
//                       MaterialPageRoute(builder: (context) => HomeScreen()),
//                     );
//                   },
//                   width: double.infinity,
//                   color: TColors.primary,
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// // شاشة إنشاء حساب العميل
// class CustomerRegistrationScreen extends StatefulWidget {
//   @override
//   _CustomerRegistrationScreenState createState() =>
//       _CustomerRegistrationScreenState();
// }

// class _CustomerRegistrationScreenState
//     extends State<CustomerRegistrationScreen> {
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _phoneController = TextEditingController();
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();

//   @override
//   Widget build(BuildContext context) {
//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: Scaffold(
//         appBar: AppBar(
//           title: Text("إنشاء حساب عميل"),
//           backgroundColor: TColors.primary,
//         ),
//         body: SingleChildScrollView(
//           child: Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Column(
//               children: [
//                 CustomTextField(
//                   labelText: "الاسم الكامل",
//                   hintText: "ادخل اسمك الكامل",
//                   controller: _nameController,
//                   prefixIcon: Icons.person,
//                 ),
//                 const SizedBox(height: 15),
//                 CustomTextField(
//                   labelText: "رقم الهاتف",
//                   hintText: "ادخل رقم هاتفك",
//                   controller: _phoneController,
//                   prefixIcon: Icons.phone,
//                   keyboardType: TextInputType.phone,
//                 ),
//                 const SizedBox(height: 15),
//                 CustomTextField(
//                   labelText: "البريد الإلكتروني",
//                   hintText: "ادخل بريدك الإلكتروني",
//                   controller: _emailController,
//                   prefixIcon: Icons.email,
//                   keyboardType: TextInputType.emailAddress,
//                 ),
//                 const SizedBox(height: 15),
//                 CustomTextField(
//                   labelText: "كلمة المرور",
//                   hintText: "ادخل كلمة المرور",
//                   controller: _passwordController,
//                   prefixIcon: Icons.lock,
//                   obscureText: true,
//                 ),
//                 const SizedBox(height: 20),
//                 CustomButton(
//                   title: "إنشاء الحساب",
//                   fontsize: 18,
//                   onPressed: () {
//                     Navigator.pushReplacement(
//                       context,
//                       MaterialPageRoute(builder: (context) => HomeScreen()),
//                     );
//                   },
//                   width: double.infinity,
//                   color: TColors.primary,
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// // WaveClipper للخلفية العلوية
// class TopWaveClipper extends CustomClipper<Path> {
//   @override
//   Path getClip(Size size) {
//     var path = Path();
//     path.lineTo(0, size.height - 50);
//     path.quadraticBezierTo(
//       size.width / 2,
//       size.height,
//       size.width,
//       size.height - 50,
//     );
//     path.lineTo(size.width, 0);
//     path.close();
//     return path;
//   }

//   @override
//   bool shouldReclip(CustomClipper<Path> oldClipper) => false;
// }

// // BottomRightWaveClipper للخلفية السفلية
// class BottomRightWaveClipper extends CustomClipper<Path> {
//   @override
//   Path getClip(Size size) {
//     var path = Path();
//     path.moveTo(size.width, 0); // بداية المسار من الزاوية العلوية اليمنى
//     path.quadraticBezierTo(
//       size.width * 0.7,
//       size.height * 0.3,
//       size.width * 0.5,
//       size.height,
//     );
//     path.lineTo(size.width, size.height);
//     path.close();
//     return path;
//   }

//   @override
//   bool shouldReclip(CustomClipper<Path> oldClipper) => false;
// }
