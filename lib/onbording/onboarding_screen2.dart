import 'dart:ui';

import 'package:agrimarket/views/constants/colors.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
class OnboardingScreen2 extends StatelessWidget {
  final VoidCallback onNext;
  final VoidCallback onSkip;

  const OnboardingScreen2({required this.onNext, required this.onSkip});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              TColors.secondry.withOpacity(0.9),
              TColors.primary.withOpacity(0.8),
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
                  Icons.eco_rounded,
                  size: 80,
                  color: Colors.white,
                ),
              ),
              
              SizedBox(height: 40),
              
              FadeInUp(
                duration: Duration(milliseconds: 1000),
                child: Text(
                  "لماذا نختلف عن الآخرين؟",
                  style: TextStyle(
                    fontSize: 28,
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
                child: Column(
                  children: [
                    _buildFeatureItem("🚜 منتجات طازجة مباشرة من المزرعة"),
                    _buildFeatureItem("💰 توفير يصل إلى 40% بدون وسطاء"),
                    _buildFeatureItem("⚡ توصيل سريع خلال 24 ساعة"),
                    _buildFeatureItem("🌱 دعم المزارعين المحليين"),
                  ],
                ),
              ),
              
              SizedBox(height: 50),
              
              FadeInUp(
                duration: Duration(milliseconds: 1400),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: onSkip,
                      child: Text(
                        "تخطي",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    SizedBox(width: 20),
                    ElevatedButton(
                      onPressed: onNext,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                        elevation: 8,
                      ),
                      child: Text(
                        "استمرار",
                        style: TextStyle(
                          fontSize: 18,
                          color: TColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            text,
            style: TextStyle(
              fontSize: 17,
              color: Colors.white,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}