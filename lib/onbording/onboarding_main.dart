import 'package:agrimarket/onbording/onboarding_manager.dart';
import 'package:agrimarket/views/login/chooes_login.dart';
import 'package:agrimarket/views/login/login.dart';
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:agrimarket/views/constants/colors.dart';

class OnboardingScreen extends StatefulWidget {
  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  void _completeOnboarding() async {
    await OnboardingManager.completeOnboarding();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen()),
    );
  }

  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<OnboardingPage> _pages = [
    OnboardingPage(
      title: "أول تطبيق متكامل",
      subtitle: "يربط المزارع بالمستهلك مباشرة\n لتعزيز الثقة بين الاطراف",
      logo: 'assets/images/logoo.png',
      color: TColors.primary,
    ),
    OnboardingPage(
      title: "توفير مضمون",
      subtitle: "وفر حتى 40%\nمقارنة بالسوق التقليدي",
      logo: 'assets/images/logoo.png',
      color: TColors.secondry,
    ),
    OnboardingPage(
      title: "جودة لامثيل لها",
      subtitle: "منتجات طازجة من المزارع المحلية\nبجودة عالية وأسعار تنافسية",
      logo: 'assets/images/logoo.png',
      color: TColors.primary2,
    ),
    OnboardingPage(
      title: "بضغطة زر",
      subtitle: "توصل لـ أفضل المنتجات\nخلال ثواني",
      logo: 'assets/images/logoo.png',
      color: TColors.warning,
    ),
  ];

  // void _skipOnboarding() {
  //   Navigator.pushReplacement(
  //     context,
  //     MaterialPageRoute(builder: (_) => RoleSelectionScreen()),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: _pages.length,
            onPageChanged: (index) => setState(() => _currentIndex = index),
            itemBuilder: (context, index) {
              return OnboardingPageWidget(page: _pages[index]);
            },
          ),

          // Skip Button (ظهر من الصفحة الثانية فقط)
          if (_currentIndex > 0)
            Positioned(
              top: 50,
              right: 20,
              child: FadeInRight(
                duration: Duration(milliseconds: 500),
                child: TextButton(
                  onPressed: _completeOnboarding,
                  child: Text(
                    "تخطي",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Column(
              children: [
                // Indicators
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children:
                      _pages.map((page) {
                        return Container(
                          width: 8,
                          height: 8,
                          margin: EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color:
                                _pages.indexOf(page) == _currentIndex
                                    ? _pages[_currentIndex].color
                                    : Colors.grey[300],
                          ),
                        );
                      }).toList(),
                ),

                SizedBox(height: 30),

                // Next Button
                if (_currentIndex < _pages.length - 1)
                  FadeInUp(
                    from: 50,
                    duration: Duration(milliseconds: 800),
                    child: ElevatedButton(
                      onPressed:
                          () => _pageController.nextPage(
                            duration: Duration(milliseconds: 500),
                            curve: Curves.easeOut,
                          ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _pages[_currentIndex].color,
                        shape: CircleBorder(),
                        padding: EdgeInsets.all(20),
                        elevation: 5,
                      ),
                      child: Icon(Icons.arrow_forward, color: Colors.white),
                    ),
                  ),

                // Get Started Button
                if (_currentIndex == _pages.length - 1)
                  FadeInUp(
                    from: 50,
                    duration: Duration(milliseconds: 800),
                    child: ElevatedButton(
                      onPressed: _completeOnboarding,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _pages[_currentIndex].color,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 16,
                        ),
                        elevation: 5,
                      ),
                      child: Text(
                        "ابدأ الآن",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingPage {
  final String title;
  final String subtitle;
  final String logo;
  final Color color;

  OnboardingPage({
    required this.title,
    required this.subtitle,
    required this.logo,
    required this.color,
  });
}

class OnboardingPageWidget extends StatelessWidget {
  final OnboardingPage page;

  const OnboardingPageWidget({required this.page});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 200,
        left: 40,
        right: 40,
      ), // رفع المحتوى للأعلى
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start, // محاذاة المحتوى للأعلى
        children: [
          // Logo Graphic (صفحة خاصة لكل شعار)
          FadeIn(
            duration: Duration(milliseconds: 600),
            child: Container(
              width: 250,
              height: 250,
              margin: EdgeInsets.only(top: 20), // رفع الشعار للأعلى
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(page.logo), // شعار خاص لكل صفحة
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),

          SizedBox(height: 30),

          // Title
          FadeInDown(
            duration: Duration(milliseconds: 500),
            child: Text(
              page.title,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
                height: 1.3,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          SizedBox(height: 20),

          // Subtitle
          FadeInUp(
            duration: Duration(milliseconds: 700),
            child: Text(
              page.subtitle,
              style: TextStyle(
                fontSize: 20,
                color: Colors.grey[600],
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
