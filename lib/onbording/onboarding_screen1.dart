import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:agrimarket/views/constants/colors.dart';

import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:agrimarket/views/constants/colors.dart';

import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:agrimarket/views/constants/colors.dart';

class OnboardingScreen1 extends StatelessWidget {
  final VoidCallback onNext;

  const OnboardingScreen1({required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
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
                  Icons.spa_rounded,
                  size: 80,
                  color: Colors.white,
                ),
              ),
              
              SizedBox(height: 40),
              
              FadeInUp(
                duration: Duration(milliseconds: 1000),
                child: Text(
                  "ثورة في عالم المنتجات الزراعية!",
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
                        "🏆 أول منصة متكاملة تربط المزارعين بالمستهلكين مباشرة",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                          height: 1.8,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 15),
                      Text(
                        "✨ جودة أعلى، أسعار أقل، وفر وقتك ومالك",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.9),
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
                    "اكتشف المزيد",
                    style: TextStyle(
                      fontSize: 18,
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