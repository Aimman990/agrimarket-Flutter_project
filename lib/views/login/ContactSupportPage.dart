import 'package:agrimarket/views/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ContactSupportDialog {
  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // المؤشر فقط
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: EdgeInsets.only(bottom: 15),
                  decoration: BoxDecoration(
                    color: TColors.secondry,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // رأس الشيت مع زر الإغلاق
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.close, size: 25),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'الدعم الفني',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'تواصل مع الإدارة لتغيير كلمة السر أو أي استفسار آخر',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),

              SizedBox(height: 15),

              // شعار التطبيق (يمكن استبداله بشعارك الفعلي)
              Image.asset(
                'assets/images/logoo.png',
                width: 80,
                height: 80,
                color: TColors.secondry,
              ),

              SizedBox(height: 15),

              // كروت التواصل
              _buildContactCard(
                icon: Icon(Icons.telegram, color: Colors.blue),
                text: 'IP4II',
                onTap: () => _launchURL('https://t.me/IP4II'),
              ),

              SizedBox(height: 15),

              _buildContactCard(
                icon: Icon(Icons.email, color: Colors.red),
                text: 'help.khayrati@gmail.com',
                onTap: () => _launchURL('mailto:help.khayrati@gmail.com'),
              ),

              SizedBox(height: 15),

              _buildContactCard(
                icon: Icon(Icons.phone, color: Colors.green),
                text: '967781913706+',
                onTap: () => _launchURL('tel:+967781913706'),
              ),

              SizedBox(height: 30),

              // وسائل التواصل الاجتماعي
              Text('تواصل معنا عبر', style: TextStyle(color: Colors.grey)),
              SizedBox(height: 15),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildSocialIcon(
                    icon: FaIcon(FontAwesomeIcons.facebook, color: Colors.blue),
                    onTap:
                        () => _launchURL(
                          'https://www.facebook.com/share/161e6q1EmA/',
                        ),
                  ),
                  SizedBox(width: 20),
                  _buildSocialIcon(
                    icon: FaIcon(
                      FontAwesomeIcons.whatsapp,
                      color: Colors.green,
                    ),
                    onTap: () => _launchURL('https://wa.me/739235036'),
                  ),
                  SizedBox(width: 20),
                  _buildSocialIcon(
                    icon: FaIcon(
                      FontAwesomeIcons.instagram,
                      color: Colors.pink,
                    ),
                    onTap:
                        () => _launchURL(
                          'https://www.instagram.com/ip4iii?igsh=MXhocG03dDgzZG1hMQ==',
                        ),
                  ),
                ],
              ),

              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  static Widget _buildContactCard({
    required Icon icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          decoration: BoxDecoration(
            color: TColors.primary.withOpacity(0.04),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: TColors.white),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: icon.color!.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: icon,
              ),
              SizedBox(width: 15),
              Expanded(child: Text(text, style: TextStyle(fontSize: 16))),
              Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _buildSocialIcon({
    required Widget icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          shape: BoxShape.circle,
        ),
        child: Center(child: icon),
      ),
    );
  }

  static Future<void> _launchURL(String url) async {
    try {
      final Uri uri = Uri.parse(url);
      if (!await canLaunchUrl(uri)) {
        throw 'Could not launch $url';
      }
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Error launching URL: $e');
    }
  }
}
