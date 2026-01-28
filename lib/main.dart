import 'package:agrimarket/onbording/onboarding_main.dart';
import 'package:agrimarket/onbording/onboarding_manager.dart';
import 'package:agrimarket/views/cart/widget/cart_provider.dart';
import 'package:agrimarket/views/home/home_screen_bottNav.dart';
import 'package:agrimarket/views/login/auth_manager.dart';
import 'package:agrimarket/views/login/login.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:agrimarket/views/favorite/favorite_provider.dart';
import 'package:agrimarket/views/home/advertisements/advert_provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // جلب جميع الحالات المطلوبة بشكل متوازي
  final results = await Future.wait([
    AuthManager.isLoggedIn(),
    OnboardingManager.isOnboardingCompleted(),
  ]);

  final isLoggedIn = results[0];
  final isOnboardingCompleted = results[1];

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
        ChangeNotifierProvider(create: (_) => AdvertisementProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: MyApp(
        isLoggedIn: isLoggedIn,
        showOnboarding: !isOnboardingCompleted,
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  final bool showOnboarding;

  const MyApp({
    super.key,
    required this.isLoggedIn,
    required this.showOnboarding,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgriMarket',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'ar', useMaterial3: false),
      home: _getHomeScreen(),

      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate, // محول اللغات للمكتبة Material
        // GlobalWidgetsLocalizations.delegate, // محول اللغات العام
        GlobalCupertinoLocalizations.delegate, // محول اللغات لـ Cupertino
      ],
      supportedLocales: [
        Locale('ar', 'SA'), // دعم اللغة العربية (المملكة العربية السعودية)
        Locale('en', 'US'), // دعم اللغة الإنجليزية (اختياري)
      ],
      locale: Locale('ar', 'SA'), // ت
    );
  }

  Widget _getHomeScreen() {
    if (showOnboarding) {
      return OnboardingScreen();
    }
    return isLoggedIn ? HomeScreen() : LoginScreen();
  }
}
