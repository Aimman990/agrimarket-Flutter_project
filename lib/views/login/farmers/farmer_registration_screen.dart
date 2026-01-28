import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:agrimarket/controller/farmer_controller.dart';
import 'package:agrimarket/views/login/login.dart';
import 'package:agrimarket/views/login/registration_utils.dart';
import 'package:agrimarket/views/widgets/custom_widget/calertdialog.dart';
import 'package:agrimarket/views/widgets/custom_widget/cbutton.dart';
import 'package:agrimarket/views/widgets/custom_widget/cmsg.dart';
import 'package:agrimarket/views/widgets/custom_widget/ctext.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:agrimarket/views/constants/colors.dart';
import 'package:agrimarket/views/login/widgets/textfiled.dart';
import 'package:permission_handler/permission_handler.dart';

class FarmerRegistrationScreen extends StatefulWidget {
  @override
  _FarmerRegistrationScreenState createState() =>
      _FarmerRegistrationScreenState();
}

class _FarmerRegistrationScreenState extends State<FarmerRegistrationScreen> {
  final List<File> _selectedImages = [];
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _farmNameController = TextEditingController();
  final TextEditingController _farmRegNumberController =
      TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  final FarmerController _farmerController = FarmerController();
  bool _isLoading = false;

  bool _validateInputs() {
    if (!RegistrationUtils.validateName(_nameController.text, context))
      return false;
    if (!RegistrationUtils.validateFarmName(_farmNameController.text, context))
      return false;
    if (!RegistrationUtils.validateFarmRegNumber(
      _farmRegNumberController.text,
      context,
    ))
      return false;
    if (!RegistrationUtils.validateLocation(_locationController.text, context))
      return false;
    if (!RegistrationUtils.validatePhone(_phoneController.text, context))
      return false;
    if (!RegistrationUtils.validateEmail(_emailController.text, context))
      return false;
    if (!RegistrationUtils.validatePassword(_passwordController.text, context))
      return false;
    if (_selectedImages.isEmpty) {
      CustomMessage.show(
        context,
        message: "يجب رفع صور الإثبات المطلوبة",
        color: TColors.error,
      );
      return false;
    }
    return true;
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final pickedSource = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => _buildImageSourceDialog(),
      backgroundColor: Colors.transparent,
    );

    if (pickedSource != null) {
      // تحديد نوع الصلاحية المطلوبة حسب المصدر والنظام
      Permission permissionRequired;
      String permissionName;

      if (pickedSource == ImageSource.camera) {
        permissionRequired = Permission.camera;
        permissionName = "الكاميرا";
      } else {
        // استخدام الصلاحية المناسبة لكل نظام
        if (Platform.isAndroid) {
          if (await _isAndroid13OrHigher()) {
            permissionRequired = Permission.photos;
            permissionName = "الصور";
          } else {
            permissionRequired = Permission.storage;
            permissionName = "التخزين";
          }
        } else {
          permissionRequired = Permission.photos;
          permissionName = "الصور";
        }
      }

      // طلب الصلاحية
      final status = await permissionRequired.request();

      if (status.isDenied) {
        CustomMessage.show(
          context,
          message: "يجب منح صلاحية $permissionName لاختيار الصور",
          color: TColors.error,
        );
        return;
      }

      if (status.isPermanentlyDenied) {
        _showPermissionSettingsDialog(permissionType: permissionName);
        return;
      }

      try {
        final List<XFile>? pickedFiles =
            pickedSource == ImageSource.camera
                ? [
                  await picker.pickImage(source: pickedSource),
                ].whereType<XFile>().toList()
                : await picker.pickMultiImage();

        if (pickedFiles != null && pickedFiles.isNotEmpty) {
          if (_selectedImages.length + pickedFiles.length > 5) {
            CustomMessage.show(
              context,
              message: "الحد الأقصى للصور هو 5 صور",
              color: TColors.error,
            );
            return;
          }
          setState(() {
            _selectedImages.addAll(pickedFiles.map((file) => File(file.path)));
          });
        }
      } on PlatformException catch (e) {
        if (e.code == 'photo_access_denied' ||
            e.code == 'camera_access_denied') {
          _showPermissionSettingsDialog(permissionType: permissionName);
        }
      }
    }
  }

  Future<bool> _isAndroid13OrHigher() async {
    final androidInfo = await DeviceInfoPlugin().androidInfo;
    return androidInfo.version.sdkInt >= 33; // SDK 33 يمثل Android 13
  }

  void _showPermissionSettingsDialog({required String permissionType}) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return CustomAlertDialog(
          title: "صلاحية مطلوبة",
          content:
              "يجب تفعيل صلاحية الوصول ل $permissionType في إعدادات التطبيق",
          firstButtonText: "فتح الإعدادات",
          secondButtonText: "إلغاء",
          backgroundColor: Colors.white,
          width: 300,
          height: 150,
          borderColor: Colors.red,
          icon: Icons.settings_outlined,

          iconColor: Colors.red,
          firstButtonBackgroundColor: Colors.red,
          autoPop: false,
          onFirstButtonPressed: () {
            openAppSettings(); // فتح إعدادات التطبيق
            Navigator.pop(context); // إغلاق الحوار بعد الفتح
          },
          onSecondButtonPressed: () {
            Navigator.pop(context); // إغلاق الحوار عند الضغط على "إلغاء"
          },
        );
      },
    );
  }

  Widget _buildImageSourceDialog() {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        decoration: BoxDecoration(
          color: TColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "اختر مصدر الصور",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: TColors.primary,
                ),
              ),
              SizedBox(height: 20),
              ListTile(
                leading: Icon(Icons.camera_alt, color: TColors.primary),
                title: Text("التقاط صورة من الكاميرا"),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.photo_library, color: TColors.primary),
                title: Text("اختيار صور من المعرض"),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
              SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("إلغاء", style: TextStyle(color: TColors.primary)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  Future<void> _registerFarmer() async {
    if (!_validateInputs()) return;

    setState(() => _isLoading = true);

    await RegistrationUtils.handleRegistrationErrors(
      context,
      () => _farmerController.registerFarmer(
        farmerName: _nameController.text.trim(),
        farmerPhone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        farmName: _farmNameController.text.trim(),
        farmRegistry: _farmRegNumberController.text.trim(),
        location: _locationController.text.trim(),
        proofImages: _selectedImages,
      ),
      onSuccess:
          () => RegistrationUtils.showSuccessDialog(
            context,
            "تم إرسال طلبك بنجاح، سيتم المراجعة والموافقة خلال 24 ساعه.\nيمكنك الانتقال للمتصفح لأدارة حسابك.",
          ),
      isFarmer: true,
    );

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            // خلفية الصورة مع تأثير الضبابية
            Positioned.fill(
              child: Image.asset('assets/images/agri.png', fit: BoxFit.cover),
            ),

            // طبقة الضبابية
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
                child: Container(color: Colors.black.withOpacity(0.3)),
              ),
            ),

            // طبقة التدرج اللوني
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    TColors.secondry.withOpacity(0.6),
                    TColors.primary.withOpacity(0.1),
                  ],
                ),
              ),
            ),

            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 40),

                    // زر الرجوع والعنوان
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        SizedBox(width: 10),
                        Text(
                          "تسجيل مزارع جديد",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 30),

                    // بطاقة النموذج
                    ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: TColors.secondry.withOpacity(0.3),
                            border: Border.all(color: TColors.warning),
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              CustomTextField(
                                labelText: "الاسم الكامل",
                                hintText: "ادخل اسمك الكامل",
                                controller: _nameController,
                                suffixIcon: Icons.person_outline,
                                filled: true,
                                fillColor: Colors.white12,
                              ),
                              SizedBox(height: 15),
                              CustomTextField(
                                labelText: "اسم المزرعة",
                                hintText: "ادخل اسم المزرعة",
                                controller: _farmNameController,
                                suffixIcon: Icons.agriculture_outlined,
                                filled: true,
                                fillColor: Colors.white12,
                              ),
                              SizedBox(height: 15),
                              CustomTextField(
                                labelText: "رقم سجل المزرعة",
                                hintText: "ادخل رقم السجل الرسمي",
                                controller: _farmRegNumberController,
                                suffixIcon: Icons.numbers_outlined,
                                keyboardType: TextInputType.phone,
                                filled: true,
                                fillColor: Colors.white12,
                              ),
                              SizedBox(height: 15),
                              CustomTextField(
                                labelText: "عنوان المزرعة",
                                hintText:
                                    "ادخل عنوان المزرعة (مثال: صنعاء ارحب)",
                                controller: _locationController,
                                suffixIcon: Icons.location_on_outlined,
                                filled: true,
                                fillColor: Colors.white12,
                              ),
                              SizedBox(height: 15),
                              CustomTextField(
                                labelText: "رقم الهاتف",
                                hintText: "ادخل رقم هاتفك",
                                controller: _phoneController,
                                suffixIcon: Icons.phone_android_outlined,
                                keyboardType: TextInputType.phone,
                                filled: true,
                                fillColor: Colors.white12,
                              ),
                              SizedBox(height: 15),
                              CustomTextField(
                                labelText: "البريد الإلكتروني",
                                hintText: "ادخل بريدك الإلكتروني",
                                controller: _emailController,
                                suffixIcon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                filled: true,
                                fillColor: Colors.white12,
                              ),
                              SizedBox(height: 15),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomTextField(
                                    labelText: "كلمة المرور",
                                    hintText: "ادخل كلمة مرور مشابه لـKhayr12@",
                                    controller: _passwordController,
                                    obscureText: true,
                                    filled: true,
                                    fillColor: Colors.white12,
                                    onChanged: (value) {
                                      setState(() {});
                                    },
                                  ),
                                  SizedBox(height: 8),
                                  RegistrationUtils.buildPasswordStrengthIndicator(
                                    _passwordController.text,
                                  ),
                                ],
                              ),
                              SizedBox(height: 20),
                              Text(
                                "صور إثبات (سجل المزرعة+ صور البطاقة الشخصيه)",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 10),
                              DottedBorder(
                                borderType: BorderType.RRect,
                                radius: Radius.circular(15),
                                dashPattern: [8, 4],
                                color: TColors.primary,
                                strokeWidth: 2,
                                child: InkWell(
                                  onTap: _pickImage,
                                  borderRadius: BorderRadius.circular(15),
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(vertical: 30),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(15),
                                      color: Colors.white10,
                                    ),
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.cloud_upload_outlined,
                                          size: 40,
                                          color: Colors.white,
                                        ),
                                        SizedBox(height: 10),
                                        Text(
                                          "انقر لرفع الصور",
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              if (_selectedImages.isNotEmpty) ...[
                                SizedBox(height: 15),
                                Text(
                                  "الصور المرفوعة (${_selectedImages.length})",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 10),
                                SizedBox(
                                  height: 100,
                                  child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: _selectedImages.length,
                                    itemBuilder: (context, index) {
                                      return Padding(
                                        padding: EdgeInsets.only(left: 8),
                                        child: Stack(
                                          children: [
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              child: Image.file(
                                                _selectedImages[index],
                                                width: 100,
                                                height: 100,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                            Positioned(
                                              top: 5,
                                              left: 5,
                                              child: GestureDetector(
                                                onTap:
                                                    () => _removeImage(index),
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    color: Colors.red,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  padding: EdgeInsets.all(2),
                                                  child: Icon(
                                                    Icons.close,
                                                    size: 16,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                              SizedBox(height: 30),
                              CustomButton(
                                title:
                                    _isLoading
                                        ? "جاري التسجيل..."
                                        : "تسجيل المزرعة",
                                fontsize: 18,
                                onPressed: _isLoading ? null : _registerFarmer,
                                width: double.infinity,
                                color: TColors.primary,
                                textColor: Colors.white,
                                elevation: 5,
                                borderRadius: 32,
                                height: 70,
                              ),
                              SizedBox(height: 15),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CustomText(
                                    title: "لدي حساب بالفعل؟",
                                    color: Colors.white,
                                    weight: FontWeight.bold,
                                    size: 16,
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      await RegistrationUtils.launchWebDashboard(
                                        context,
                                      );
                                    },
                                    child: CustomText(
                                      title: "تسجيل الدخول",
                                      color: TColors.primary,
                                      weight: FontWeight.bold,
                                      size: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
