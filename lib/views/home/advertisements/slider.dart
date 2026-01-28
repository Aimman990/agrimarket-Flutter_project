import 'package:agrimarket/views/constants/api_constants.dart';
import 'package:agrimarket/views/home/advertisements/advert_provider.dart';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shimmer/shimmer.dart'; // استيراد مكتبة Shimmer
import 'package:agrimarket/views/constants/colors.dart';
import 'package:agrimarket/views/widgets/custom_widget/cimages.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart'; // إضافة Provider
import 'package:shared_preferences/shared_preferences.dart'; // إضافة هذه المكتبة للتعامل مع SharedPreferences

class SliderPage extends StatefulWidget {
  @override
  _SliderPageState createState() => _SliderPageState();
}

class _SliderPageState extends State<SliderPage> {
  List<Map<String, dynamic>> advertisements = [];
  List<Map<String, dynamic>> activeAdvertisements = [];
  int _currentIndex = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchAdvertisements();
  }

  Future<void> fetchAdvertisements() async {
    setState(() {
      isLoading = true;
    });

    try {
      // استرداد التوكن من SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('user_token');

      // التحقق من وجود التوكن
      if (token == null) {
        throw Exception('Token is missing. Please login again.');
      }

      // إرسال الطلب مع الرؤوس
      final response = await http.get(
        Uri.parse('${ApiConstants.ApiUrl}/advertisements'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // إضافة التوكن هنا
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          advertisements =
              data
                  .map(
                    (ad) => {
                      'advert_id': ad['advert_id'],
                      'name': ad['name'],
                      'description': ad['description'],
                      'image': '${ApiConstants.ApiWeb}/${ad['image']}',
                      'start_date': ad['start_date'],
                      'end_date': ad['end_date'],
                      'status': ad['status'],
                    },
                  )
                  .toList();

          // تصفية الإعلانات النشطة فقط
          activeAdvertisements =
              advertisements.where((ad) => ad['status'] == 'active').toList();

          isLoading = false;
        });
      } else {
        throw Exception('Failed to load advertisements');
      }
    } catch (e) {
      print('Error fetching advertisements: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  void _showAdvertisementDetails(Map<String, dynamic> advertisement) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 60,
                    height: 8,
                    margin: EdgeInsets.only(bottom: 4),
                    decoration: BoxDecoration(
                      color: TColors.primary,
                      borderRadius: BorderRadius.circular(32),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    icon: Icon(Icons.close, color: Colors.red, size: 32),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomImages(
                          imagesPath: advertisement['image'],
                          width: double.infinity,
                          height: 200,
                          fit: BoxFit.fill,
                        ),
                        SizedBox(height: 16),
                        Text(
                          advertisement['name'],
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        // جزء الوصف القابل للنقر
                        Linkify(
                          text: advertisement['description'],
                          style: TextStyle(fontSize: 14, color: Colors.black),
                          linkStyle: TextStyle(
                            fontSize: 14,
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                          ),
                          onOpen: (link) async {
                            final Uri url = Uri.parse(link.url);
                            if (await canLaunchUrl(url)) {
                              await launchUrl(url);
                            } else {
                              print('Could not launch $url');
                            }
                          },
                        ),
                        SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildShimmerEffect() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Column(
        children: [
          CarouselSlider.builder(
            itemCount: 4, // عدد الإعلانات الوهمية
            itemBuilder: (context, index, _) {
              return Container(
                width: 400,
                height: 190,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  color: Colors.white,
                ),
              );
            },
            options: CarouselOptions(
              height: 190,
              autoPlay: true,
              enlargeCenterPage: true,
            ),
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (index) {
              return Container(
                width: 8,
                height: 8,
                margin: EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // الحصول على مزود الإعلانات
    final advertisementProvider = Provider.of<AdvertisementProvider>(context);

    // إذا كان Provider يقوم بتحميل البيانات، نستخدم Shimmer
    if (advertisementProvider.isLoading) {
      return _buildShimmerEffect(); // عرض Shimmer أثناء التحميل
    }

    // تصفية الإعلانات النشطة فقط من بيانات Provider
    final activeAdvertisements =
        advertisementProvider.advertisements
            .where((ad) => ad['status'] == 'active')
            .toList();

    if (activeAdvertisements.isEmpty) {
      return Center(
        // child: Text(
        //   'لا توجد إعلانات نشطة حالياً',
        //   style: TextStyle(fontSize: 18, color: Colors.grey),
        // ),
      );
    }

    return Column(
      children: [
        SizedBox(height: 8),
        CarouselSlider.builder(
          itemCount: activeAdvertisements.length,
          itemBuilder: (context, index, _) {
            final advertisement = activeAdvertisements[index];
            return GestureDetector(
              onTap: () => _showAdvertisementDetails(advertisement),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                ),
                child: CustomImages(
                  imagesPath: advertisement['image'],
                  width: 400,
                  height: 200,
                  border: Border.all(color: Colors.grey),
                  showGradient: false,
                  fit: BoxFit.fill,
                ),
              ),
            );
          },
          options: CarouselOptions(
            height: 200,
            autoPlay: true,
            enlargeCenterPage: true,
            onPageChanged: (index, _) => setState(() => _currentIndex = index),
          ),
        ),
        SizedBox(height: 8),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(activeAdvertisements.length, (index) {
              return Container(
                width: _currentIndex == index ? 24 : 8,
                height: 8,
                margin: EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  shape: BoxShape.rectangle,
                  color: _currentIndex == index ? TColors.primary : Colors.grey,
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
