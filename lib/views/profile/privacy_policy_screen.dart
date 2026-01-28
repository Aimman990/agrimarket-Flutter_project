import 'package:flutter/material.dart';
import 'package:agrimarket/views/constants/colors.dart';
import 'package:agrimarket/views/constants/sizes.dart';
import 'package:agrimarket/views/widgets/custom_widget/cicons.dart';
import 'package:agrimarket/views/widgets/custom_widget/ctext.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: CustomText(
            title: "سياسة الخصوصية",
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
              _buildPrivacyText(
                "مرحبًا بك في تطبيق خيراتي. نحن نقدر خصوصيتك ونلتزم بحماية بياناتك الشخصية. توضح هذه السياسة كيفية جمعنا واستخدامنا وحمايتنا لمعلوماتك الشخصية.",
              ),
              SizedBox(height: 15),

              _buildSectionTitle("ما هي المعلومات التي نجمعها؟"),
              _buildPrivacyText(
                "نحن نجمع المعلومات التالية:\n"
                "- الاسم الكامل.\n"
                "- رقم الهاتف.\n"
                "- البريد الإلكتروني (إن وجد).\n"
                "- الموقع الجغرافي (اختياري).\n"
                "- أي بيانات أخرى تقدمها لنا طواعية.",
              ),
              SizedBox(height: 15),

              _buildSectionTitle("كيف نستخدم بياناتك؟"),
              _buildPrivacyText(
                "نستخدم بياناتك للأغراض التالية:\n"
                "- تسجيل الحساب وتحسين تجربتك في التطبيق.\n"
                "- التواصل معك بشأن الطلبات أو الاستفسارات.\n"
                "- تحسين خدماتنا وتقديم توصيات مخصصة لك.\n"
                "- إرسال تحديثات حول العروض والمنتجات الجديدة.",
              ),
              SizedBox(height: 15),

              _buildSectionTitle("مشاركة البيانات مع أطراف ثالثة"),
              _buildPrivacyText(
                "لن نشارك بياناتك مع أي أطراف ثالثة دون إذنك الصريح، إلا في الحالات التالية:\n"
                "- عند الضرورة القانونية مثل تنفيذ القوانين أو أوامر المحكمة.\n"
                "- لحماية حقوق وأمان التطبيق والمستخدمين الآخرين.\n"
                "- مع الشركاء الذين يساعدوننا في تقديم الخدمات (مثل معالجة الدفع).",
              ),
              SizedBox(height: 15),

              _buildSectionTitle("أمان البيانات"),
              _buildPrivacyText(
                "نحن نتخذ جميع التدابير الأمنية اللازمة لحماية بياناتك من الوصول غير المصرح به أو الضياع. ومع ذلك، لا يمكننا ضمان أمان البيانات بنسبة 100% أثناء نقلها عبر الإنترنت.",
              ),
              SizedBox(height: 15),

              _buildSectionTitle("حقوق المستخدم"),
              _buildPrivacyText(
                "لديك الحق في:\n"
                "- الاطلاع على بياناتك الشخصية المخزنة لدينا.\n"
                "- تعديل أو حذف بياناتك الشخصية.\n"
                "- سحب الموافقة على استخدام بياناتك في أي وقت.",
              ),
              SizedBox(height: 15),

              _buildSectionTitle("التغييرات على سياسة الخصوصية"),
              _buildPrivacyText(
                "قد نقوم بتحديث سياسة الخصوصية من وقت لآخر. سيتم إعلامك بأي تغييرات عبر التطبيق أو البريد الإلكتروني.",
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

  Widget _buildPrivacyText(String text) {
    return CustomText(
      title: text,
      size: TSizes.fontSizeMd,
      color: TColors.gray2Color,
      textAlign: TextAlign.justify,
    );
  }
}
