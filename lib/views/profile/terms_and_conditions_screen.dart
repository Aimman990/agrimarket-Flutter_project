import 'package:flutter/material.dart';
import 'package:agrimarket/views/constants/colors.dart';
import 'package:agrimarket/views/constants/sizes.dart';
import 'package:agrimarket/views/widgets/custom_widget/cicons.dart';
import 'package:agrimarket/views/widgets/custom_widget/ctext.dart';

class TermsAndConditionsScreen extends StatelessWidget {
  const TermsAndConditionsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,

      child: Scaffold(
        appBar: AppBar(
          title: CustomText(
            title: "الشروط والأحكام",
            size: TSizes.fontSizeXl,
            color: TColors.white,
          ),
          backgroundColor: TColors.primary,
          elevation: 0,
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle("مقدمة"),
              _buildTermsText(
                "مرحبًا بك في تطبيق خيراتي. باستخدام هذا التطبيق، فإنك توافق على الالتزام بالشروط والأحكام التالية. إذا كنت لا توافق على أي من هذه الشروط، يرجى عدم استخدام التطبيق.",
              ),
              SizedBox(height: 15),

              _buildSectionTitle("حقوق الاستخدام"),
              _buildTermsText(
                "1. يُسمح لك باستخدام التطبيق لأغراض شخصية فقط.\n"
                "2. يُمنع تمامًا استخدام التطبيق لأي أغراض غير قانونية أو غير أخلاقية.\n"
                "3. يجب عليك الالتزام بجميع القوانين المحلية والدولية أثناء استخدام التطبيق.",
              ),
              SizedBox(height: 15),

              _buildSectionTitle("الحساب الشخصي"),
              _buildTermsText(
                "1. يجب أن تكون المعلومات التي تقدمها عند تسجيل الحساب دقيقة وكاملة.\n"
                "2. أنت المسؤول الوحيد عن حماية بيانات حسابك (مثل اسم المستخدم وكلمة المرور).\n"
                "3. يحق لنا تعليق أو إنهاء حسابك إذا تم اكتشاف أي نشاط غير قانوني أو مخالف للشروط.",
              ),
              SizedBox(height: 15),

              _buildSectionTitle("المسؤولية القانونية"),
              _buildTermsText(
                "1. نحن لا نتحمل أي مسؤولية عن الأضرار الناتجة عن استخدام التطبيق.\n"
                "2. نحن نبذل قصارى جهدنا لضمان دقة المعلومات المقدمة، لكننا لا نضمن ذلك بنسبة 100%.\n"
                "3. أنت توافق على تعويضنا عن أي خسائر ناجمة عن استخدامك غير الصحيح للتطبيق.",
              ),
              SizedBox(height: 15),

              _buildSectionTitle("التغييرات على الشروط والأحكام"),
              _buildTermsText(
                "نحتفظ بالحق في تحديث أو تعديل هذه الشروط والأحكام في أي وقت. سيتم إعلامك بأي تغييرات عبر التطبيق أو البريد الإلكتروني.",
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return CustomText(
      title: title,
      size: TSizes.fontSizeLg,
      weight: FontWeight.bold,
      color: TColors.primary,
    );
  }

  Widget _buildTermsText(String text) {
    return CustomText(
      title: text,
      size: TSizes.fontSizeMd,
      color: TColors.gray2Color,
      textAlign: TextAlign.justify,
    );
  }
}
