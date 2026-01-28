import 'dart:ui';

import 'package:agrimarket/controller/customer_controller.dart';
import 'package:agrimarket/views/login/registration_utils.dart';
import 'package:agrimarket/views/login/login.dart';
import 'package:agrimarket/views/widgets/custom_widget/ctext.dart';
import 'package:flutter/material.dart';
import 'package:agrimarket/views/constants/colors.dart';
import 'package:agrimarket/views/login/widgets/textfiled.dart';
import 'package:agrimarket/views/widgets/custom_widget/cbutton.dart';

class CustomerRegistrationScreen extends StatefulWidget {
  @override
  _CustomerRegistrationScreenState createState() =>
      _CustomerRegistrationScreenState();
}

class _CustomerRegistrationScreenState
    extends State<CustomerRegistrationScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  final CustomerController _customerController = CustomerController();
  bool _isLoading = false;

  bool _validateInputs() {
    if (!RegistrationUtils.validateName(_nameController.text, context))
      return false;
    if (!RegistrationUtils.validateLocation(_locationController.text, context))
      return false;
    if (!RegistrationUtils.validatePhone(_phoneController.text, context))
      return false;
    if (!RegistrationUtils.validateEmail(_emailController.text, context))
      return false;
    if (!RegistrationUtils.validatePassword(_passwordController.text, context))
      return false;
    return true;
  }

  Future<void> _registerCustomer() async {
    if (!_validateInputs()) return;

    setState(() => _isLoading = true);

    await RegistrationUtils.handleRegistrationErrors(
      context,
      () => _customerController.registerCustomer(
        customerName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        location: _locationController.text.trim(),
      ),
      onSuccess:
          () => RegistrationUtils.showSuccessDialog(
            context,
            "تم إنشاء حسابك بنجاح. يمكنك الآن تسجيل الدخول.",
          ),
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
                          "تسجيل عميل جديد",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 60),

                    // بطاقة النموذج
                    ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: TColors.secondry.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(32),
                            border: Border.all(
                              color: TColors.warning,
                              width: 1.5,
                            ),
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
                                labelText: "العنوان",
                                hintText: "ادخل عنوانك",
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
                              SizedBox(height: 30),
                              CustomButton(
                                title:
                                    _isLoading
                                        ? "جاري التسجيل..."
                                        : "تسجيل حساب جديد",
                                fontsize: 18,
                                onPressed:
                                    _isLoading ? null : _registerCustomer,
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
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => LoginScreen(),
                                        ),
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
