import 'package:flutter/material.dart';

import '../constants/sizes.dart';

class ss extends StatelessWidget {
  const ss({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: TSizes.appBarHeight,
        title: const Text(
          "خيراتي",
          style: TextStyle(
            fontFamily: 'ar',
            fontSize: 25,
          ),
        ),
        elevation: 0,
        // backgroundColor: isDarkTheme
        //     ? TColors.secondry
        //     : TColors.primary, // تغيير لون الخلفية حسب الثيم
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'مرحبًا بك في تطبيقنا!',
              style: TextStyle(fontSize: 24),
            ),
            const SizedBox(height: 20),
            // ElevatedButton(
            //   onPressed: () {
            //     onThemeChanged(); // تغيير الثيم عند الضغط على الزر
            //   },
            //   child: Text(isDarkTheme
            //       ? 'العودة إلى الثيم الفاتح'
            //       : 'تغيير إلى الثيم الداكن'),
            // ),
            Container(
              height: 200,

              color: Theme.of(context).appBarTheme.backgroundColor,
              // child: Text("hk smmsks ksks"),
            ),
          ],
        ),
      ),
    );
  }
}
