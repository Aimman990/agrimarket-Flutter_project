import 'dart:ui';
import 'package:agrimarket/views/constants/api_constants.dart';
import 'package:agrimarket/views/home/home_screen_bottNav.dart';
import 'package:agrimarket/views/login/ContactSupportPage.dart';
import 'package:agrimarket/views/login/chooes_login.dart';
import 'package:agrimarket/views/login/registration_utils.dart';
import 'package:agrimarket/views/login/widgets/textfiled.dart';
import 'package:agrimarket/views/widgets/custom_widget/ctext.dart';
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:agrimarket/views/constants/colors.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  // FocusNodes للتحكم في الحقول
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  // دالة تسجيل الدخول
  Future<void> _login() async {
    setState(() => _isLoading = true);
    await RegistrationUtils.handleLoginProcess(
      context: context,
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      loginEndpoint: '${ApiConstants.ApiUrl}/customerLogin',
      onSuccess: (userData) async {
        debugPrint("User Data: $userData");
        // استخراج اسم المستخدم من الحقل message
        // استخراج اسم المستخدم من الحقل message
        String userName = userData['message'] ?? 'مستخدم'; // القيمة الافتراضية

        await _saveUserData(
          token: userData['token'],
          userId: userData['customer_id'],
          roleId: userData['role_id'],
          userName: userName,
        );
        // عرض رسالة الترحيب باسم المستخدم
        RegistrationUtils.showLoginSuccess(
          context,
          "تم تسجيل الدخول بنجاح",
          userName,
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomeScreen()),
        );
      },
    );
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  // دالة لحفظ بيانات المستخدم في SharedPreferences
  Future<void> _saveUserData({
    required String token,
    required int userId,
    required int roleId,
    required String userName,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_token', token);
    await prefs.setInt('user_id', userId);
    await prefs.setInt('role_id', roleId);
    await prefs.setString('user_name', userName);
    await prefs.setBool('is_logged_in', true);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        resizeToAvoidBottomInset:
            true, // <--- تأكد من أن هذه القيمة مضبوطة على true
        body: GestureDetector(
          onTap: () {
            // إلغاء التركيز عن الحقول وإغلاق لوحة المفاتيح
            FocusScope.of(context).unfocus();
          },
          child: Stack(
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
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ), // <--- هذا يجعل الشاشة تتحرك للأعلى عند ظهور لوحة المفاتيح
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.04,
                      ),
                      // الشعار والعنوان مع تأثيرات حركية
                      FadeInDown(
                        duration: Duration(milliseconds: 800),
                        child: Column(
                          children: [
                            Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: TColors.primary.withOpacity(0.8),
                                shape: BoxShape.circle,
                              ),
                              child: Image.asset(
                                'assets/images/logoo.png',
                                width: 120,
                                height: 120,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 12),
                            Text(
                              "خيراتي",
                              style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              " حيث تلتقي مع منتاجاتك باافضل الاسعار.",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 24),
                      // بطاقة تسجيل الدخول مع تأثيرات حركية
                      FadeInUp(
                        duration: Duration(milliseconds: 1000),
                        child: Card(
                          elevation: 8,
                          color: TColors.secondry.withOpacity(0.6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(32),
                            side: BorderSide(color: TColors.warning),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(28.0),
                            child: Column(
                              children: [
                                FadeInUp(
                                  duration: Duration(milliseconds: 1200),
                                  child: Text(
                                    "تسجيل الدخول",
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: TColors.white,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 24),
                                // حقل البريد الإلكتروني
                                CustomTextField(
                                  labelText: "البريد الإلكتروني",
                                  hintText: "ادخل بريدك الإلكتروني",
                                  controller: _emailController,
                                  focusNode:
                                      _emailFocusNode, // <--- إضافة FocusNode
                                  suffixIcon: Icons.email_outlined,
                                  keyboardType: TextInputType.emailAddress,
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.1),
                                ),
                                SizedBox(height: 15),
                                // حقل كلمة المرور
                                CustomTextField(
                                  labelText: "كلمة المرور",
                                  hintText: "ادخل كلمة مرور",
                                  controller: _passwordController,
                                  focusNode:
                                      _passwordFocusNode, // <--- إضافة FocusNode
                                  obscureText: true,
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.1),
                                ),
                                SizedBox(height: 12),
                                // نسيت كلمة المرور؟
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: FadeInUp(
                                    duration: Duration(milliseconds: 1500),
                                    child: TextButton(
                                      onPressed: () {
                                        ContactSupportDialog.show(context);
                                      },
                                      child: Text(
                                        "نسيت كلمة المرور؟",
                                        style: TextStyle(
                                          color: TColors.primary,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 12),
                                // زر تسجيل الدخول
                                FadeInUp(
                                  duration: Duration(milliseconds: 1700),
                                  child: SizedBox(
                                    width: double.infinity,
                                    height: 60,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            32,
                                          ),
                                        ),
                                      ),
                                      onPressed: _isLoading ? null : _login,
                                      child:
                                          _isLoading
                                              ? CircularProgressIndicator(
                                                color: Colors.white,
                                              )
                                              : Container(
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    colors: [
                                                      TColors.primary,
                                                      TColors.secondry,
                                                    ],
                                                    begin: Alignment.centerLeft,
                                                    end: Alignment.centerRight,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(32),
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    "تسجيل الدخول",
                                                    style: TextStyle(
                                                      fontSize: 18,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 16),
                                // إنشاء حساب جديد
                                FadeInUp(
                                  duration: Duration(milliseconds: 1800),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      CustomText(
                                        title: "ليس لدي حساب؟",
                                        color: TColors.white,
                                        size: 16,
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder:
                                                  (_) => RoleSelectionScreen(),
                                            ),
                                          );
                                        },
                                        child: CustomText(
                                          title: "إنشاء حساب",
                                          color: TColors.primary,
                                          weight: FontWeight.bold,
                                          size: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }
}
