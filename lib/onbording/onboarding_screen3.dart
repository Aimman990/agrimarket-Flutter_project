import 'dart:ui';

import 'package:agrimarket/views/constants/colors.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';

class OnboardingScreen3 extends StatelessWidget {
  final VoidCallback onGetStarted;

  const OnboardingScreen3({required this.onGetStarted});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              TColors.primary.withOpacity(0.8),
              TColors.secondry.withOpacity(0.9),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeInDown(
                duration: Duration(milliseconds: 800),
                child: Icon(
                  Icons.celebration_rounded,
                  size: 80,
                  color: Colors.white,
                ),
              ),
              
              SizedBox(height: 40),
              
              FadeInUp(
                duration: Duration(milliseconds: 1000),
                child: Text(
                  "جاهز لبدء الرحلة؟",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        blurRadius: 10,
                        color: Colors.black.withOpacity(0.3),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              
              SizedBox(height: 30),
              
              FadeInUp(
                duration: Duration(milliseconds: 1200),
                child: Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        "انضم إلى آلاف العملاء الذين يثقون بنا لتوصيل أفضل المنتجات الزراعية إلى منازلهم",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                          height: 1.8,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 15),
                      Text(
                        "سجل الآن واحصل على خصم 15% على أول طلبية!",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.amber[200],
                          fontWeight: FontWeight.bold,
                          height: 1.8,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              
              SizedBox(height: 50),
              
              FadeInUp(
                duration: Duration(milliseconds: 1400),
                child: ElevatedButton(
                  onPressed: onGetStarted,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 50, vertical: 18),
                    elevation: 10,
                  ),
                  child: Text(
                    "ابدأ التسوق الآن!",
                    style: TextStyle(
                      fontSize: 20,
                      color: TColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}