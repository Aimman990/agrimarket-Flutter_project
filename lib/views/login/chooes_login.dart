import 'package:agrimarket/views/login/login.dart';
import 'package:flutter/material.dart';
import 'package:agrimarket/views/constants/colors.dart';
import 'package:agrimarket/views/login/customers/CustomerRegistrationScreen.dart';
import 'package:agrimarket/views/login/farmers/farmer_registration_screen.dart';
import 'package:agrimarket/views/login/ContactSupportPage.dart';
import 'package:animate_do/animate_do.dart';
import 'dart:ui';

class RoleSelectionScreen extends StatefulWidget {
  @override
  _RoleSelectionScreenState createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  String? _selectedRole;

  void _navigateToRegistrationScreen(BuildContext context) {
    if (_selectedRole == 'farmer') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => FarmerRegistrationScreen()),
      );
    } else if (_selectedRole == 'customer') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CustomerRegistrationScreen()),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('يرجى اختيار دور قبل المتابعة')));
    }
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
                filter: ImageFilter.blur(
                  sigmaX: 8.0,
                  sigmaY: 8.0,
                ), // زيادة الضبابية
                child: Container(
                  color: Colors.black.withOpacity(0.4),
                ), // زيادة الشفافية
              ),
            ),

            // طبقة التدرج اللوني
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    TColors.secondry.withOpacity(0.4), // تخفيف التدرج
                    TColors.primary.withOpacity(0.05),
                  ],
                ),
              ),
            ),

            SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.04),

                  // الشعار والعنوان مع تأثيرات
                  FadeInDown(
                    duration: Duration(milliseconds: 800),
                    child: Column(
                      children: [
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: TColors.primary,

                            // تخفيف الشفافية
                            shape: BoxShape.circle,
                          ),
                          child: Image.asset(
                            'assets/images/logoo.png',
                            width: 120,
                            height: 120,
                            color: Colors.white.withOpacity(0.9), // تخفيف اللون
                          ),
                        ),
                        SizedBox(height: 20),
                        Text(
                          "مرحبًا بك في تطبيق خيراتي",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white.withOpacity(0.9), // تخفيف اللون
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          "اختر دورك للبدء في التطبيق",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white.withOpacity(0.7), // تخفيف اللون
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 40),

                  // بطاقات اختيار الدور مع تأثيرات
                  FadeInUp(
                    duration: Duration(milliseconds: 1000),
                    child: Column(
                      children: [
                        // بطاقة المزارع
                        _buildRoleCard(
                          title: "مزارع",
                          description: "انضم كمنتج للمحاصيل والمنتجات الزراعية",
                          icon: Icons.agriculture,
                          role: 'farmer',
                          gradient: LinearGradient(
                            colors: [
                              TColors.primary, // تخفيف اللون
                              TColors.primary,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),

                        SizedBox(height: 20),

                        // بطاقة العميل
                        _buildRoleCard(
                          title: "عميل",
                          description: "انضم كمشتري للمنتجات الزراعية الطازجة",
                          icon: Icons.shopping_basket,
                          role: 'customer',
                          gradient: LinearGradient(
                            colors: [
                              TColors.secondry, // تخفيف اللون
                              TColors.secondry,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 100),

                  // زر "لدي حساب بالفعل" مع تأثير
                  FadeInUp(
                    duration: Duration(milliseconds: 1200),
                    child: TextButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => LoginScreen()),
                        );
                      },
                      child: Text(
                        "لدي حساب بالفعل",
                        style: TextStyle(color: Colors.white),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 24,
                        ),
                        side: BorderSide(
                          color: Colors.white.withOpacity(0.5),
                        ), // تخفيف الحدود
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
                  ),

                  // // زر المساعدة مع تأثير وربط بالدعم الفني
                  // FadeInUp(
                  //   duration: Duration(milliseconds: 1400),
                  //   child: TextButton(
                  //     onPressed: () {
                  //       ContactSupportDialog.show(context);
                  //     },
                  //     child: Text(
                  //       "هل تحتاج مساعدة؟",
                  //       style: TextStyle(color: Colors.white),
                  //     ),
                  //     style: TextButton.styleFrom(
                  //       padding: const EdgeInsets.symmetric(
                  //         vertical: 12,
                  //         horizontal: 24,
                  //       ),
                  //       side: BorderSide(
                  //         color: Colors.white.withOpacity(0.5),
                  //       ), // تخفيف الحدود
                  //       shape: RoundedRectangleBorder(
                  //         borderRadius: BorderRadius.circular(30),
                  //       ),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleCard({
    required String title,
    required String description,
    required IconData icon,
    required String role,
    required Gradient gradient,
  }) {
    return GestureDetector(
      onTap: () {
        setState(() => _selectedRole = role);
        _navigateToRegistrationScreen(context);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: double.infinity,
        height: 160,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: gradient,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15), // تخفيف الظل
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: 195,
              bottom: 0,
              child: Icon(
                icon,
                size: 130,
                color: Colors.white.withOpacity(0.15), // تخفيف الأيقونة
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white.withOpacity(0.95), // تخفيف بسيط للنص
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.85), // تخفيف النص
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
