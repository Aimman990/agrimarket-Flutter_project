import 'dart:io';
import 'package:flutter/material.dart';

import 'cbutton.dart';
import 'ctext.dart';

  void showExitDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => Expanded(
      child: AlertDialog(
        title: Expanded(
          child: CustomText(
            title: 'تأكيد الخروج',
            textAlign: TextAlign.center,
            weight: FontWeight.bold,
            color: const Color.fromARGB(255, 255, 17, 0),
          ),
        ),
        content: CustomText(
            title: 'هل أنت متأكد من رغبتك في تسجيل الخروج من التطبيق؟'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30.0),
        ),
        actions: [
          Expanded(
            child: CustomButton(
              title: " الغاء",
              onPressed: () {
                Navigator.of(context).pop(false);
              },
            ),
          ),
          Expanded(
            child: CustomButton(
              title: "خروج",
              onPressed: () {
                Navigator.of(context).pop(true);
                exit(0);
              },
            ),
          ),
        ],
      ),
    ),
  );
}
