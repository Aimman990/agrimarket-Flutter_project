// import 'dart:io';
// import 'package:agrimarket/controller/order_controller.dart';
// import 'package:agrimarket/models/order.dart';
// import 'package:agrimarket/views/constants/api_constants.dart';
// import 'package:agrimarket/views/constants/colors.dart';
// import 'package:agrimarket/views/login/widgets/textfiled.dart';
// import 'package:agrimarket/views/widgets/custom_widget/cbutton.dart';
// import 'package:agrimarket/views/widgets/custom_widget/cmsg.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:intl/intl.dart' show DateFormat;
// import 'package:permission_handler/permission_handler.dart';
// import 'package:provider/provider.dart';
// import 'package:printing/printing.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:path_provider/path_provider.dart';

// class PaymentPage extends StatefulWidget {
//   final List<Order> cartItems;
//   final double totalAmount;

//   const PaymentPage({
//     Key? key,
//     required this.cartItems,
//     required this.totalAmount,
//   }) : super(key: key);

//   @override
//   _PaymentPageState createState() => _PaymentPageState();
// }

// class _PaymentPageState extends State<PaymentPage> {
//   List<File> _selectedImages = [];
//   final ImagePicker _picker = ImagePicker();
//   String _paymentMethod = 'عند الاستلام';
//   String? _notes;
//   bool _isLoading = false;

//   @override
//   Widget build(BuildContext context) {
//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: Scaffold(
//         appBar: AppBar(
//           title: const Text('إتمام عملية الشراء'),
//           backgroundColor: TColors.primary,
//           centerTitle: true,
//         ),
//         body:
//             _isLoading
//                 ? const Center(child: CircularProgressIndicator())
//                 : SingleChildScrollView(
//                   padding: const EdgeInsets.all(16.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         'طريقة الدفع',
//                         style: TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                           color: TColors.primary,
//                         ),
//                       ),
//                       const SizedBox(height: 16),
//                       _buildPaymentMethodRadio(
//                         'عند الاستلام',
//                         'سيتم الدفع عند استلام الطلب',
//                         Icons.payment,
//                       ),
//                       const SizedBox(height: 16),
//                       _buildPaymentMethodRadio(
//                         'حوالة بنكية',
//                         'سيتم التحويل البنكي ثم رفع الإيصال',
//                         Icons.account_balance,
//                       ),
//                       const SizedBox(height: 24),

//                       // عرض حقل رفع الإيصال فقط إذا كانت طريقة الدفع "حوالة بنكية"
//                       if (_paymentMethod == 'حوالة بنكية') ...[
//                         const Text(
//                           'صورة الإيصال',
//                           style: TextStyle(
//                             fontSize: 20,
//                             fontWeight: FontWeight.bold,
//                             color: TColors.primary,
//                           ),
//                         ),
//                         const SizedBox(height: 8),
//                         const Text(
//                           'الرجاء رفع صورة إيصال التحويل البنكي',
//                           style: TextStyle(color: Colors.grey),
//                         ),
//                         const SizedBox(height: 16),
//                         _buildImageUploadSection(),
//                         const SizedBox(height: 16),
//                       ],

//                       const Divider(height: 32),
//                       const Text(
//                         'ملاحظات (اختياري)',
//                         style: TextStyle(fontSize: 16, color: TColors.primary),
//                       ),
//                       const SizedBox(height: 8),
//                       CustomTextField(
//                         labelText: "labelText",
//                         hintText: "أدخل ملاحظاتك هنا",
//                         maxLength: 3,
//                         onChanged: (value) => _notes = value,
//                       ),
//                       const Divider(height: 32),
//                       _buildOrderSummary(),
//                       const SizedBox(height: 32),
//                       CustomButton(
//                         onPressed: _confirmOrder,
//                         title: 'تأكيد الطلب',
//                         width: double.infinity,
//                         height: 50,
//                         fontsize: 18,
//                       ),
//                     ],
//                   ),
//                 ),
//       ),
//     );
//   }

//   Widget _buildPaymentMethodRadio(
//     String title,
//     String subtitle,
//     IconData icon,
//   ) {
//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//         side: BorderSide(
//           color:
//               _paymentMethod == title ? TColors.primary : Colors.grey.shade300,
//           width: 1.5,
//         ),
//       ),
//       child: ListTile(
//         leading: Icon(icon, color: TColors.primary),
//         title: Text(title),
//         subtitle: Text(subtitle),
//         trailing: Radio<String>(
//           value: title,
//           groupValue: _paymentMethod,
//           onChanged: (value) {
//             setState(() {
//               _paymentMethod = value!;
//               if (value != 'حوالة بنكية') {
//                 _selectedImages.clear();
//               }
//             });
//           },
//           activeColor: TColors.primary,
//         ),
//         onTap: () {
//           setState(() {
//             _paymentMethod = title;
//             if (title != 'حوالة بنكية') {
//               _selectedImages.clear();
//             }
//           });
//         },
//       ),
//     );
//   }

//   Widget _buildImageUploadSection() {
//     return Column(
//       children: [
//         if (_selectedImages.isNotEmpty)
//           SizedBox(
//             height: 120,
//             child: ListView.builder(
//               scrollDirection: Axis.horizontal,
//               itemCount: _selectedImages.length,
//               itemBuilder: (context, index) {
//                 return Stack(
//                   children: [
//                     Container(
//                       width: 100,
//                       height: 100,
//                       margin: const EdgeInsets.only(right: 8),
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(8),
//                         image: DecorationImage(
//                           image: FileImage(_selectedImages[index]),
//                           fit: BoxFit.cover,
//                         ),
//                       ),
//                     ),
//                     Positioned(
//                       top: 0,
//                       left: 0,
//                       child: IconButton(
//                         icon: const Icon(Icons.close, color: Colors.red),
//                         onPressed: () => _removeImage(index),
//                       ),
//                     ),
//                   ],
//                 );
//               },
//             ),
//           ),

//         ElevatedButton(
//           style: ElevatedButton.styleFrom(
//             backgroundColor: TColors.primary,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(8),
//             ),
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           ),
//           onPressed: _pickImage,
//           child: const Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Icon(Icons.upload, color: Colors.white),
//               SizedBox(width: 8),
//               Text('رفع صورة الإيصال', style: TextStyle(color: Colors.white)),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildOrderSummary() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'ملخص الطلب',
//           style: TextStyle(
//             fontSize: 20,
//             fontWeight: FontWeight.bold,
//             color: TColors.primary,
//           ),
//         ),
//         const SizedBox(height: 16),
//         ...widget.cartItems.map((item) => _buildOrderItem(item)).toList(),
//         const Divider(),
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             const Text(
//               'المجموع الكلي:',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             Text(
//               '${widget.totalAmount.toStringAsFixed(2)} ر.س',
//               style: const TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//                 color: TColors.primary,
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   Widget _buildOrderItem(Order item) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: Row(
//         children: [
//           ClipRRect(
//             borderRadius: BorderRadius.circular(8),
//             child:
//                 item.product.productImages.isNotEmpty
//                     ? Image.network(
//                       '${ApiConstants.ApiUrl}/${item.product.productImages[0]}',
//                       width: 60,
//                       height: 60,
//                       fit: BoxFit.cover,
//                       errorBuilder: (_, __, ___) => const Icon(Icons.image),
//                     )
//                     : const Icon(Icons.shopping_cart, size: 60),
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   item.product.productName,
//                   style: const TextStyle(fontWeight: FontWeight.bold),
//                 ),
//                 Text('الكمية: ${item.quantity}'),
//               ],
//             ),
//           ),
//           Text(
//             '${item.totalAmount.toStringAsFixed(2)} ر.س',
//             style: const TextStyle(color: TColors.primary),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _pickImage() async {
//     try {
//       final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
//       if (pickedFile != null) {
//         setState(() {
//           if (_selectedImages.length < 1) {
//             _selectedImages.add(File(pickedFile.path));
//           } else {
//             CustomMessage.show(
//               context,
//               message: "يمكنك رفع صورة واحدة فقط للإيصال",
//               color: TColors.error,
//             );
//           }
//         });
//       }
//     } on PlatformException catch (e) {
//       if (e.code == 'photo_access_denied') {
//         _showPermissionSettingsDialog();
//       }
//     }
//   }

//   void _showPermissionSettingsDialog() {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: const Text("صلاحية مطلوبة"),
//           content: const Text(
//             "يجب تفعيل صلاحية الوصول للصور في إعدادات التطبيق",
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text("إلغاء"),
//             ),
//             TextButton(
//               onPressed: () {
//                 openAppSettings();
//                 Navigator.pop(context);
//               },
//               child: const Text(
//                 "فتح الإعدادات",
//                 style: TextStyle(color: Colors.red),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   void _removeImage(int index) {
//     setState(() {
//       _selectedImages.removeAt(index);
//     });
//   }

//   Future<void> _confirmOrder() async {
//     if (_paymentMethod == 'حوالة بنكية' && _selectedImages.isEmpty) {
//       CustomMessage.show(
//         context,
//         message: "الرجاء رفع صورة إيصال التحويل",
//         color: TColors.error,
//       );
//       return;
//     }

//     setState(() => _isLoading = true);

//     try {
//       // إنشاء الطلبات في السيرفر
//       final orderController = OrderController();
//       List<Order> createdOrders = [];

//       for (var item in widget.cartItems) {
//         final order = await orderController.createOrder(
//           customerId: item.customerId,
//           farmerId: item.farmerId,
//           productId: item.productId,
//           quantity: item.quantity,
//           paymentMethod: _paymentMethod,
//           notes: _notes,
//           receiptImagePath:
//               _paymentMethod == 'حوالة بنكية'
//                   ? _selectedImages.first.path
//                   : null,
//         );
//         createdOrders.add(order);
//       }

//       // عرض صفحة تأكيد الطلب
//       await Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder:
//               (context) => OrderConfirmationPage(
//                 orders: createdOrders,
//                 paymentMethod: _paymentMethod,
//                 totalAmount: widget.totalAmount,
//               ),
//         ),
//       );

//       // إفراغ السلة بعد التأكيد
//       Navigator.of(context).popUntil((route) => route.isFirst);
//     } catch (e) {
//       CustomMessage.show(
//         context,
//         message: "حدث خطأ أثناء تأكيد الطلب: ${e.toString()}",
//         color: TColors.error,
//       );
//     } finally {
//       if (mounted) {
//         setState(() => _isLoading = false);
//       }
//     }
//   }
// }

// class OrderConfirmationPage extends StatelessWidget {
//   final List<Order> orders;
//   final String paymentMethod;
//   final double totalAmount;

//   const OrderConfirmationPage({
//     Key? key,
//     required this.orders,
//     required this.paymentMethod,
//     required this.totalAmount,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: Scaffold(
//         appBar: AppBar(
//           title: const Text('تأكيد الطلب'),
//           backgroundColor: TColors.primary,
//           centerTitle: true,
//         ),
//         body: SingleChildScrollView(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             children: [
//               const Icon(Icons.check_circle, color: Colors.green, size: 80),
//               const SizedBox(height: 16),
//               const Text(
//                 'تم تأكيد طلبك بنجاح',
//                 style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 'رقم الطلب: ${orders.first.orderId}',
//                 style: const TextStyle(fontSize: 18, color: Colors.grey),
//               ),
//               const SizedBox(height: 32),
//               _buildOrderDetails(),
//               const SizedBox(height: 32),
//               if (paymentMethod == 'حوالة بنكية') _buildReceiptInfo(),
//               const SizedBox(height: 24),
//               Row(
//                 children: [
//                   Expanded(
//                     child: CustomButton(
//                       onPressed: () => _printOrder(context),
//                       title: 'طباعة الفاتورة',
//                       color: Colors.grey[200],
//                       textColor: TColors.primary,
//                     ),
//                   ),
//                   const SizedBox(width: 16),
//                   Expanded(
//                     child: CustomButton(
//                       onPressed:
//                           () => Navigator.of(
//                             context,
//                           ).popUntil((route) => route.isFirst),
//                       title: 'العودة للرئيسية',
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildOrderDetails() {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             const Text(
//               'تفاصيل الطلب',
//               style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//             ),
//             const Divider(),
//             ...orders.map((order) => _buildOrderItem(order)).toList(),
//             const Divider(),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text('طريقة الدفع:', style: TextStyle(fontSize: 16)),
//                 Text(paymentMethod, style: const TextStyle(fontSize: 16)),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text('المجموع الكلي:', style: TextStyle(fontSize: 16)),
//                 Text(
//                   '${totalAmount.toStringAsFixed(2)} ر.س',
//                   style: const TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                     color: TColors.primary,
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildOrderItem(Order order) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: Row(
//         children: [
//           ClipRRect(
//             borderRadius: BorderRadius.circular(8),
//             child:
//                 order.product.productImages.isNotEmpty
//                     ? Image.network(
//                       '${ApiConstants.ApiUrl}/${order.product.productImages[0]}',
//                       width: 60,
//                       height: 60,
//                       fit: BoxFit.cover,
//                       errorBuilder: (_, __, ___) => const Icon(Icons.image),
//                     )
//                     : const Icon(Icons.shopping_cart, size: 60),
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   order.product.productName,
//                   style: const TextStyle(fontWeight: FontWeight.bold),
//                 ),
//                 Text('الكمية: ${order.quantity}'),
//                 Text('السعر: ${order.product.price} ر.س'),
//               ],
//             ),
//           ),
//           Text(
//             '${order.totalAmount.toStringAsFixed(2)} ر.س',
//             style: const TextStyle(color: TColors.primary),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildReceiptInfo() {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: const Padding(
//         padding: EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'معلومات التحويل',
//               style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//             ),
//             Divider(),
//             Text('يرجى التحقق من صحة معلومات التحويل:'),
//             SizedBox(height: 8),
//             Text('• اسم البنك: البنك الأهلي'),
//             Text('• رقم الحساب: 1234567890'),
//             Text('• اسم المستفيد: سوق المزارع'),
//             SizedBox(height: 8),
//             Text(
//               'سيتم مراجعة إيصال التحويل وتفعيل الطلب خلال 24 ساعة',
//               style: TextStyle(color: Colors.grey),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Future<void> _printOrder(BuildContext context) async {
//     try {
//       final pdf = pw.Document();

//       // تحميل صورة الشعار (استبدل بمسار صورتك)
//       final logoImage = pw.MemoryImage(
//         (await rootBundle.load('assets/images/logo.png')).buffer.asUint8List(),
//       );

//       // تحميل صورة الإيصال إذا وجدت
//       pw.MemoryImage? receiptImage;
//       if (orders.first.receiptImage != null &&
//           orders.first.receiptImage!.isNotEmpty) {
//         try {
//           final imageFile = File(orders.first.receiptImage!);
//           if (await imageFile.exists()) {
//             receiptImage = pw.MemoryImage(imageFile.readAsBytesSync());
//           }
//         } catch (e) {
//           debugPrint('Error loading receipt image: $e');
//         }
//       }

//       // Add page to the PDF
//       pdf.addPage(
//         pw.Page(
//           pageFormat: PdfPageFormat.a4,
//           build: (pw.Context context) {
//             return pw.Directionality(
//               textDirection: pw.TextDirection.rtl,
//               child: pw.Column(
//                 crossAxisAlignment: pw.CrossAxisAlignment.start,
//                 children: [
//                   // Header
//                   pw.Container(
//                     decoration: pw.BoxDecoration(
//                       color: PdfColor.fromInt(TColors.primary.value),
//                     ),
//                     padding: const pw.EdgeInsets.all(16),
//                     child: pw.Row(
//                       mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//                       children: [
//                         pw.SizedBox(
//                           width: 50,
//                           height: 50,
//                           child: pw.Image(logoImage),
//                         ),
//                         pw.Text(
//                           'خيراتي للتسوق الزراعي',
//                           style: pw.TextStyle(
//                             color: PdfColors.white,
//                             fontSize: 24,
//                             fontWeight: pw.FontWeight.bold,
//                           ),
//                         ),
//                         pw.SizedBox(width: 50), // للحفاظ على التوازن
//                       ],
//                     ),
//                   ),
//                   pw.SizedBox(height: 20),

//                   // عنوان الفاتورة
//                   pw.Center(
//                     child: pw.Text(
//                       'تفاصيل طلب المزارع',
//                       style: pw.TextStyle(
//                         fontSize: 20,
//                         fontWeight: pw.FontWeight.bold,
//                         color: PdfColor.fromInt(TColors.primary.value),
//                       ),
//                     ),
//                   ),
//                   pw.SizedBox(height: 10),
//                   pw.Divider(),

//                   // معلومات المزارع
//                   pw.Text(
//                     'اسم المزارع: ${orders.first.farmer.farmerName}',
//                     style: pw.TextStyle(
//                       fontSize: 16,
//                       fontWeight: pw.FontWeight.bold,
//                     ),
//                   ),
//                   pw.SizedBox(height: 20),

//                   // معلومات الطلب الأساسية
//                   pw.Row(
//                     mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//                     children: [
//                       pw.Text(
//                         'رقم الطلب: ${orders.first.orderId}',
//                         style: const pw.TextStyle(fontSize: 14),
//                       ),
//                       pw.Text(
//                         'تاريخ الطلب: ${DateFormat('yyyy/MM/dd - HH:mm').format(orders.first.orderDate)}',
//                         style: const pw.TextStyle(fontSize: 14),
//                       ),
//                     ],
//                   ),
//                   pw.SizedBox(height: 10),
//                   pw.Row(
//                     mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//                     children: [
//                       pw.Text(
//                         'اسم العميل: ${orders.first.customer.customerName}',
//                         style: const pw.TextStyle(fontSize: 14),
//                       ),
//                       pw.Text(
//                         'حالة الطلب: ${orders.first.status}',
//                         style: pw.TextStyle(
//                           fontSize: 14,
//                           color:
//                               orders.first.status == 'مؤكد'
//                                   ? PdfColors.green
//                                   : PdfColors.red,
//                         ),
//                       ),
//                     ],
//                   ),
//                   pw.SizedBox(height: 10),
//                   pw.Text(
//                     'طريقة الدفع: ${orders.first.paymentMethod}',
//                     style: const pw.TextStyle(fontSize: 14),
//                   ),
//                   pw.SizedBox(height: 20),

//                   // جدول المنتجات
//                   pw.Table(
//                     border: pw.TableBorder.all(),
//                     children: [
//                       pw.TableRow(
//                         decoration: pw.BoxDecoration(
//                           color: PdfColor.fromInt(
//                             TColors.primary.withOpacity(0.2).value,
//                           ),
//                         ),
//                         children: [
//                           pw.Padding(
//                             padding: const pw.EdgeInsets.all(8),
//                             child: pw.Text(
//                               'المنتج',
//                               style: pw.TextStyle(
//                                 fontWeight: pw.FontWeight.bold,
//                               ),
//                               textAlign: pw.TextAlign.center,
//                             ),
//                           ),
//                           pw.Padding(
//                             padding: const pw.EdgeInsets.all(8),
//                             child: pw.Text(
//                               'السعر',
//                               style: pw.TextStyle(
//                                 fontWeight: pw.FontWeight.bold,
//                               ),
//                               textAlign: pw.TextAlign.center,
//                             ),
//                           ),
//                           pw.Padding(
//                             padding: const pw.EdgeInsets.all(8),
//                             child: pw.Text(
//                               'الكمية',
//                               style: pw.TextStyle(
//                                 fontWeight: pw.FontWeight.bold,
//                               ),
//                               textAlign: pw.TextAlign.center,
//                             ),
//                           ),
//                           pw.Padding(
//                             padding: const pw.EdgeInsets.all(8),
//                             child: pw.Text(
//                               'المجموع',
//                               style: pw.TextStyle(
//                                 fontWeight: pw.FontWeight.bold,
//                               ),
//                               textAlign: pw.TextAlign.center,
//                             ),
//                           ),
//                         ],
//                       ),
//                       ...orders
//                           .map(
//                             (order) => pw.TableRow(
//                               children: [
//                                 pw.Padding(
//                                   padding: const pw.EdgeInsets.all(8),
//                                   child: pw.Text(
//                                     order.product.productName,
//                                     textAlign: pw.TextAlign.center,
//                                   ),
//                                 ),
//                                 pw.Padding(
//                                   padding: const pw.EdgeInsets.all(8),
//                                   child: pw.Text(
//                                     '${order.product.price.toStringAsFixed(2)} ر.س',
//                                     textAlign: pw.TextAlign.center,
//                                   ),
//                                 ),
//                                 pw.Padding(
//                                   padding: const pw.EdgeInsets.all(8),
//                                   child: pw.Text(
//                                     order.quantity.toString(),
//                                     textAlign: pw.TextAlign.center,
//                                   ),
//                                 ),
//                                 pw.Padding(
//                                   padding: const pw.EdgeInsets.all(8),
//                                   child: pw.Text(
//                                     '${order.totalAmount.toStringAsFixed(2)} ر.س',
//                                     textAlign: pw.TextAlign.center,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           )
//                           .toList(),
//                     ],
//                   ),
//                   pw.SizedBox(height: 20),

//                   // المجموع الكلي
//                   pw.Align(
//                     alignment: pw.Alignment.centerLeft,
//                     child: pw.Container(
//                       padding: const pw.EdgeInsets.all(12),
//                       decoration: pw.BoxDecoration(
//                         border: pw.Border.all(),
//                         borderRadius: pw.BorderRadius.circular(8),
//                       ),
//                       child: pw.Text(
//                         'المبلغ الإجمالي: ${totalAmount.toStringAsFixed(2)} ر.س',
//                         style: pw.TextStyle(
//                           fontSize: 16,
//                           fontWeight: pw.FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ),
//                   pw.SizedBox(height: 20),

//                   // صورة الإيصال إذا وجدت
//                   if (receiptImage != null) ...[
//                     pw.Text(
//                       'صورة الإيصال:',
//                       style: pw.TextStyle(
//                         fontSize: 16,
//                         fontWeight: pw.FontWeight.bold,
//                       ),
//                     ),
//                     pw.SizedBox(height: 10),
//                     pw.Center(
//                       child: pw.Container(
//                         width: 200,
//                         height: 200,
//                         child: pw.Image(receiptImage!, fit: pw.BoxFit.contain),
//                       ),
//                     ),
//                     pw.SizedBox(height: 20),
//                   ] else ...[
//                     pw.Text(
//                       'صورة الإيصال: لا يوجد',
//                       style: pw.TextStyle(
//                         fontSize: 16,
//                         fontWeight: pw.FontWeight.bold,
//                       ),
//                     ),
//                     pw.SizedBox(height: 20),
//                   ],

//                   // الملاحظات
//                   pw.Text(
//                     'الملاحظات: ${orders.first.notes ?? 'لا يوجد'}',
//                     style: pw.TextStyle(
//                       fontSize: 16,
//                       fontWeight: pw.FontWeight.bold,
//                     ),
//                   ),
//                   pw.SizedBox(height: 30),

//                   // Footer
//                   pw.Divider(),
//                   pw.Text(
//                     'تاريخ الطباعة: ${DateFormat('yyyy/MM/dd - HH:mm').format(DateTime.now())}',
//                     style: const pw.TextStyle(fontSize: 12),
//                   ),
//                   pw.SizedBox(height: 10),
//                   pw.Center(
//                     child: pw.Text(
//                       'شكراً لاختياركم خيراتي للتسوق الزراعي',
//                       style: pw.TextStyle(
//                         fontSize: 14,
//                         fontWeight: pw.FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                   pw.SizedBox(height: 10),
//                   pw.Text(
//                     'ملاحظات هامة:',
//                     style: pw.TextStyle(
//                       fontSize: 12,
//                       fontWeight: pw.FontWeight.bold,
//                     ),
//                   ),
//                   pw.Text(
//                     '- لا يتم استلام الطلب إلا بعرض الوثيقة الرسمية للطلب',
//                     style: const pw.TextStyle(fontSize: 12),
//                   ),
//                   pw.Text(
//                     '- يرجى الاحتفاظ بهذه الفاتورة كإثبات للطلب',
//                     style: const pw.TextStyle(fontSize: 12),
//                   ),
//                   pw.Text(
//                     '- للاستفسارات يرجى التواصل على الرقم 123456789',
//                     style: const pw.TextStyle(fontSize: 12),
//                   ),
//                 ],
//               ),
//             );
//           },
//         ),
//       );

//       // حفظ وطباعة الملف
//       final output = await getTemporaryDirectory();
//       final file = File("${output.path}/order_${orders.first.orderId}.pdf");
//       await file.writeAsBytes(await pdf.save());

//       // عرض خيارات الطباعة
//       await Printing.layoutPdf(
//         onLayout: (PdfPageFormat format) async => pdf.save(),
//       );

//       CustomMessage.show(
//         context,
//         message: "تم حفظ الفاتورة بنجاح",
//         color: Colors.green,
//       );
//     } catch (e) {
//       debugPrint('Error generating PDF: $e');
//       CustomMessage.show(
//         context,
//         message: "حدث خطأ أثناء طباعة الفاتورة",
//         color: TColors.error,
//       );
//     }
//   }
// }

// // Navigator.push(
// //   context,
// //   MaterialPageRoute(
// //     builder: (context) => PaymentPage(
// //       cartItems: cartItems, // قائمة الطلبات في السلة
// //       totalAmount: totalAmount, // المجموع الكلي
// //     ),
// //   ),
// // );
