// import 'dart:io';
// import 'dart:convert';
// import 'package:agrimarket/views/widgets/custom_widget/cicons.dart';
// import 'package:agrimarket/views/widgets/custom_widget/ctext.dart';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'package:agrimarket/controller/customer_controller.dart';
// import 'package:agrimarket/views/constants/api_constants.dart';
// import 'package:agrimarket/views/login/registration_utils.dart';
// import 'package:agrimarket/views/login/login.dart';
// import 'package:agrimarket/views/constants/sizes.dart';
// import 'package:agrimarket/views/constants/colors.dart';
// import 'package:agrimarket/views/widgets/custom_widget/cmsg.dart';

// class ProfileController with ChangeNotifier {
//   final CustomerController _customerController = CustomerController();
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController phoneController = TextEditingController();
//   final TextEditingController locationController = TextEditingController();
//   final TextEditingController emailController = TextEditingController();

//   XFile? imageFile;
//   String userName = 'تحميل...';
//   int customerId = 0;
//   bool isLoading = true;

//   Future<void> loadInitialData() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       customerId = prefs.getInt('user_id') ?? 0;
//       userName = prefs.getString('user_name') ?? 'اسم العميل';

//       nameController.text = userName;
//       phoneController.text = prefs.getString('phone') ?? '';
//       locationController.text = prefs.getString('location') ?? '';
//       emailController.text = prefs.getString('email') ?? '';

//       if (customerId != 0) await _loadCustomerData();
//       await _loadImage();
//       isLoading = false;
//       notifyListeners();
//     } catch (e) {
//       isLoading = false;
//       notifyListeners();
//       throw e;
//     }
//   }

//   Future<void> _loadCustomerData() async {
//     try {
//       final customer = await _customerController.fetchCustomerById(customerId);
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.setString('user_name', customer.customerName);
//       await prefs.setString('phone', customer.phone ?? '');
//       await prefs.setString('location', customer.location ?? '');
//       await prefs.setString('email', customer.email ?? '');

//       userName = customer.customerName;
//       nameController.text = customer.customerName;
//       phoneController.text = customer.phone ?? '';
//       locationController.text = customer.location ?? '';
//       emailController.text = customer.email ?? '';

//       notifyListeners();
//     } catch (e) {
//       throw Exception('فشل في جلب بيانات السيرفر: ${e.toString()}');
//     }
//   }

//   Future<void> _loadImage() async {
//     try {
//       SharedPreferences prefs = await SharedPreferences.getInstance();
//       String? imagePath = prefs.getString('imagePath');
//       if (imagePath != null && await File(imagePath).exists()) {
//         imageFile = XFile(imagePath);
//         notifyListeners();
//       }
//     } catch (e) {
//       throw Exception('Error loading image: $e');
//     }
//   }

//   Future<void> pickImage(BuildContext context) async {
//     final ImagePicker picker = ImagePicker();
//     final pickedSource = await showModalBottomSheet<ImageSource>(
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
//                         size: TSizes.fontSizeLg,
//                         weight: FontWeight.bold,
//                       ),
//                       SizedBox(width: 48),
//                     ],
//                   ),
//                 ),
//                 Divider(),
//                 ListTile(
//                   leading: CustomIcon(icon: Icons.camera),
//                   title: CustomText(title: 'التقاط صورة من الكاميرا'),
//                   onTap: () => Navigator.pop(context, ImageSource.camera),
//                 ),
//                 ListTile(
//                   leading: CustomIcon(icon: Icons.image),
//                   title: CustomText(title: 'اختيار صورة من المعرض'),
//                   onTap: () => Navigator.pop(context, ImageSource.gallery),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );

//     if (pickedSource != null) {
//       try {
//         final XFile? pickedFile = await picker.pickImage(source: pickedSource);
//         if (pickedFile != null) {
//           final appDir = await getApplicationDocumentsDirectory();
//           final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
//           final savedImage = await File(
//             pickedFile.path,
//           ).copy('${appDir.path}/$fileName');
//           final prefs = await SharedPreferences.getInstance();
//           await prefs.setString('imagePath', savedImage.path);
//           imageFile = XFile(savedImage.path);
//           notifyListeners();
//           CustomMessage.show(context, message: 'تم تحديث الصورة بنجاح');
//         }
//       } catch (e) {
//         CustomMessage.show(
//           context,
//           message: 'حدث خطأ أثناء اختيار الصورة: ${e.toString()}',
//         );
//       }
//     }
//   }

//   Future<void> updateProfile(BuildContext context) async {
//     if (!RegistrationUtils.validateName(nameController.text, context)) {
//       return;
//     }

//     if (emailController.text.isNotEmpty &&
//         !RegistrationUtils.validateEmail(emailController.text, context)) {
//       return;
//     }

//     if (phoneController.text.isNotEmpty &&
//         !RegistrationUtils.validatePhone(phoneController.text, context)) {
//       return;
//     }

//     try {
//       isLoading = true;
//       notifyListeners();

//       final updatedCustomer = await _customerController.updateCustomer(
//         customerId: customerId,
//         customerName: nameController.text,
//         phone: phoneController.text,
//         email: emailController.text,
//         location: locationController.text,
//       );

//       final prefs = await SharedPreferences.getInstance();
//       await prefs.setString('user_name', updatedCustomer.customerName);
//       await prefs.setString('phone', updatedCustomer.phone ?? '');
//       await prefs.setString('location', updatedCustomer.location ?? '');
//       await prefs.setString('email', updatedCustomer.email ?? '');

//       userName = updatedCustomer.customerName;
//       isLoading = false;
//       notifyListeners();

//       CustomMessage.show(context, message: 'تم تحديث البيانات بنجاح');
//       Navigator.pop(context);
//     } catch (e) {
//       isLoading = false;
//       notifyListeners();
//       RegistrationUtils.handleRegistrationErrors(
//         context,
//         () async {
//           return await _customerController.updateCustomer(
//             customerId: customerId,
//             customerName: nameController.text,
//             phone: phoneController.text,
//             email: emailController.text,
//             location: locationController.text,
//           );
//         },
//         onSuccess: () {
//           CustomMessage.show(context, message: 'تم تحديث البيانات بنجاح');
//           Navigator.pop(context);
//         },
//       );
//     }
//   }

//   Future<void> deleteAccount(BuildContext context) async {
//     try {
//       isLoading = true;
//       notifyListeners();
//       await _customerController.deleteCustomer(customerId);
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.clear();
//       Navigator.pushAndRemoveUntil(
//         context,
//         MaterialPageRoute(builder: (context) => LoginScreen()),
//         (Route<dynamic> route) => false,
//       );
//       CustomMessage.show(context, message: 'تم حذف الحساب بنجاح');
//     } catch (e) {
//       isLoading = false;
//       notifyListeners();
//       CustomMessage.show(
//         context,
//         message: 'حدث خطأ أثناء حذف الحساب: ${e.toString()}',
//       );
//     }
//   }

//   Future<void> logout(BuildContext context) async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.remove('user_token');
//       await prefs.remove('user_id');
//       await prefs.remove('role_id');
//       await prefs.remove('user_name');
//       await prefs.remove('imagePath');
//       await prefs.setBool('is_logged_in', false);
//       Navigator.pushAndRemoveUntil(
//         context,
//         MaterialPageRoute(builder: (context) => LoginScreen()),
//         (Route<dynamic> route) => false,
//       );
//     } catch (e) {
//       CustomMessage.show(
//         context,
//         message: 'حدث خطأ أثناء تسجيل الخروج: ${e.toString()}',
//       );
//     }
//   }

//   Future<void> sendComplaintOrSuggestion(
//     BuildContext context,
//     String name,
//     String type,
//     String description,
//   ) async {
//     try {
//       isLoading = true;
//       notifyListeners();

//       final prefs = await SharedPreferences.getInstance();
//       final userId = prefs.getInt('user_id');
//       final token = prefs.getString('user_token');

//       if (userId == null || token == null) {
//         throw Exception('يجب تسجيل الدخول أولاً');
//       }

//       final response = await http.post(
//         Uri.parse('${ApiConstants.ApiUrl}/complaints-and-suggestions'),
//         headers: {
//           'Content-Type': 'application/json',
//           'Authorization': 'Bearer $token',
//         },
//         body: jsonEncode({
//           'name': name,
//           'type': type,
//           'description': description,
//           'submitted_by_id': userId,
//         }),
//       );

//       if (response.statusCode == 201) {
//         CustomMessage.show(context, message: 'تم إرسال $type بنجاح');
//       } else {
//         final errorData = jsonDecode(response.body);
//         throw Exception(errorData['message'] ?? 'فشل في إرسال $type');
//       }
//     } catch (e) {
//       throw Exception('حدث خطأ: ${e.toString()}');
//     } finally {
//       isLoading = false;
//       notifyListeners();
//     }
//   }
// }
