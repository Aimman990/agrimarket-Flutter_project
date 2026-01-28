import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:agrimarket/views/constants/api_constants.dart';
import 'package:agrimarket/views/login/ContactSupportPage.dart';
import 'package:flutter/material.dart';
import 'package:agrimarket/views/widgets/custom_widget/calertdialog.dart';
import 'package:agrimarket/views/widgets/custom_widget/cmsg.dart';
import 'package:agrimarket/views/constants/colors.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class DialogAction {
  final String text;
  final VoidCallback onPressed;

  const DialogAction({required this.text, required this.onPressed});
}

class RegistrationUtils {
  // ==================== دوال التحقق من المدخلات ====================
  static bool validateName(String name, BuildContext context) {
    // إزالة المسافات الزائدة من البداية والنهاية
    String trimmedName = name.trim();

    // تقسيم النص إلى كلمات وتصفية العناصر الفارغة
    List<String> words =
        trimmedName.split(' ').where((word) => word.isNotEmpty).toList();

    if (trimmedName.isEmpty) {
      _showFieldError(context, "الاسم الكامل", "يجب إدخال الاسم الكامل");
      return false;
    } else if (words.length < 4) {
      _showFieldError(
        context,
        "الاسم الكامل",
        "يجب أن يكون الاسم رباعي على الأقل",
      );
      return false;
    }
    return true;
  }

  static bool validatePhone(String phone, BuildContext context) {
    if (phone.isEmpty) {
      _showFieldError(context, "رقم الهاتف", "يجب إدخال رقم الهاتف");
      return false;
    } else {
      if (phone.length != 9) {
        _showFieldError(
          context,
          "رقم الهاتف",
          "يجب أن يتكون رقم الهاتف من 9 أرقام",
        );
        return false;
      }
      if (!phone.startsWith(RegExp(r'77|73|70|78|71'))) {
        _showFieldError(
          context,
          "رقم الهاتف",
          "يجب أن يبدأ رقم الهاتف بـ 77 أو 73 أو 70 أو 78 أو 71",
        );
        return false;
      }
    }
    return true;
  }

  static bool validateEmail(String email, BuildContext context) {
    if (email.isEmpty) {
      _showFieldError(
        context,
        "البريد الإلكتروني",
        "يجب إدخال البريد الإلكتروني",
      );
      return false;
    } else if (!email.contains("@") || !email.contains(".")) {
      _showFieldError(
        context,
        "البريد الإلكتروني",
        "البريد الإلكتروني غير صحيح",
      );
      return false;
    }
    return true;
  }

  static bool validatePassword(String password, BuildContext context) {
    if (password.isEmpty) {
      _showFieldError(context, "كلمة المرور", "يجب إدخال كلمة المرور");
      return false;
    } else {
      final passwordError = _validatePassword(password);
      if (passwordError != null) {
        _showFieldError(context, "كلمة المرور", passwordError);
        return false;
      }
    }
    return true;
  }

  static bool validateFarmName(String farmName, BuildContext context) {
    if (farmName.isEmpty) {
      _showFieldError(context, "اسم المزرعة", "يجب إدخال اسم المزرعة");
      return false;
    }
    return true;
  }

  static bool validateFarmRegNumber(String regNumber, BuildContext context) {
    if (regNumber.isEmpty) {
      _showFieldError(context, "رقم سجل المزرعة", "يجب إدخال رقم السجل");
      return false;
    }
    return true;
  }

  static String? _validatePassword(String password) {
    if (password.length < 7) return "يجب أن تكون كلمة المرور 7 أحرف على الأقل";
    if (!password.contains(RegExp(r'[A-Z]')))
      return "يجب أن تحتوي على حرف كبير واحد على الأقل";
    if (!password.contains(RegExp(r'[a-z]')))
      return "يجب أن تحتوي على حرف صغير واحد على الأقل";
    if (!password.contains(RegExp(r'[0-9]')))
      return "يجب أن تحتوي على رقم واحد على الأقل";
    if (!password.contains(RegExp(r'[@\$!%*?&]')))
      return "يجب أن تحتوي على رمز خاص (@\$!%*?&)";
    if (password.contains(RegExp(r'[ء-ي]')))
      return "يجب ألا تحتوي على أحرف عربية";
    return null;
  }

  static bool validateLocation(String location, BuildContext context) {
    if (location.isEmpty) {
      _showFieldError(context, "العنوان", "يجب إدخال العنوان");
      return false;
    }
    return true;
  }

  static void _showFieldError(
    BuildContext context,
    String fieldName,
    String error,
  ) {
    CustomMessage.show(
      context,
      message: "$fieldName: $error",
      color: TColors.error,
    );
  }

  // ==================== دوال حساب قوة كلمة المرور ====================
  static int calculatePasswordStrength(String password) {
    int strength = 0;

    if (password.length >= 7) strength++;
    if (password.contains(RegExp(r'[A-Z]'))) strength++;
    if (password.contains(RegExp(r'[a-z]'))) strength++;
    if (password.contains(RegExp(r'[0-9]'))) strength++;
    if (password.contains(RegExp(r'[@\$!%*?&]'))) strength++;

    return strength;
  }

  static Widget buildPasswordStrengthIndicator(String password) {
    if (password.isEmpty) return SizedBox();

    final strength = calculatePasswordStrength(password);
    Color color;
    String text;

    switch (strength) {
      case 1:
        color = Colors.red;
        text = "ضعيفة جداً";
        break;
      case 2:
        color = Colors.orange;
        text = "ضعيفة";
        break;
      case 3:
        color = Colors.yellow;
        text = "متوسطة";
        break;
      case 4:
        color = Colors.lightGreenAccent;
        text = "قوية";
        break;
      case 5:
        color = TColors.primary;
        text = "قوية جداً";
        break;
      default:
        color = Colors.grey;
        text = "";
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(
          value: strength / 5,
          backgroundColor: Colors.grey[300],
          color: color,
          minHeight: 6,
          borderRadius: BorderRadius.circular(32),
        ),
        SizedBox(height: 4),
        Text(
          "قوة كلمة المرور: $text",
          style: TextStyle(color: color, fontSize: 12),
        ),
      ],
    );
  }

  // ==================== دوال عرض الأخطاء والرسائل ====================
  static void showNetworkErrorDialog(
    BuildContext context,
    VoidCallback onRetry,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return CustomAlertDialog(
          title: "خطأ في الشبكة",
          content: "حدث خطأ في الاتصال بالشبكة\nيرجى المحاولة مرة أخرى ",
          firstButtonText: "إعادة المحاولة",
          secondButtonText: "إلغاء",
          backgroundColor: Colors.white,
          width: 300,
          height: 150,
          borderColor: Colors.red,
          icon: Icons.wifi_off_outlined,
          iconColor: Colors.red,
          firstButtonBackgroundColor: Colors.red,
          onFirstButtonPressed: onRetry,
          onSecondButtonPressed: () {},
        );
      },
    );
  }

  static void showServerErrorDialog(
    BuildContext context,
    VoidCallback onRetry,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return CustomAlertDialog(
          title: "خطأ في السيرفر",
          content: "حدث خطأ في الاتصال بالسيرفر\nيرجى المحاولة مرة أخرى ",
          firstButtonText: "إعادة المحاولة",
          secondButtonText: "إلغاء",
          backgroundColor: Colors.white,
          width: 300,
          height: 150,
          borderColor: Colors.red,
          icon: Icons.dns_outlined,
          iconColor: Colors.red,
          firstButtonBackgroundColor: Colors.red,
          onFirstButtonPressed: onRetry,
          onSecondButtonPressed: () {},
        );
      },
    );
  }

  static void showConnectionErrorDialog(
    BuildContext context,
    VoidCallback onRetry,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return CustomAlertDialog(
          title: "خطأ في الاتصال",
          content:
              "تعذر الاتصال بالسيرفر أو قاعدة البيانات\nيرجى المحاولة مرة أخرى ",
          firstButtonText: "إعادة المحاولة",
          secondButtonText: "إلغاء",
          backgroundColor: Colors.white,
          width: 300,
          height: 150,
          borderColor: Colors.red,
          icon: Icons.error_outline,
          iconColor: Colors.red,
          firstButtonBackgroundColor: Colors.red,
          onFirstButtonPressed: onRetry,
          onSecondButtonPressed: () {},
        );
      },
    );
  }

  static void showTimeoutErrorDialog(
    BuildContext context,
    VoidCallback onRetry,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return CustomAlertDialog(
          title: "انتهت مهلة الاتصال",
          content:
              "تعذر الاتصال انتهت المهلة المحددة للانتظار\nيرجى المحاولة مرة أخرى ",
          firstButtonText: "إعادة المحاولة",
          secondButtonText: "إلغاء",
          backgroundColor: Colors.white,
          width: 300,
          height: 150,
          borderColor: Colors.red,
          icon: Icons.error_outline,
          iconColor: Colors.red,
          firstButtonBackgroundColor: Colors.red,
          onFirstButtonPressed: onRetry,
          onSecondButtonPressed: () {},
        );
      },
    );
  }

  static void showEmailExistsError(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return CustomAlertDialog(
          title: "البريد الإلكتروني مستخدم",
          content:
              "البريد الإلكتروني مستخدم بالفعل. يرجى استخدام بريد إلكتروني آخر.",
          firstButtonText: "حسناً",
          secondButtonText: "إلغاء",
          backgroundColor: Colors.white,
          width: 300,
          height: 150,
          borderColor: Colors.orange,
          icon: Icons.email_outlined,
          iconColor: Colors.orange,
          firstButtonBackgroundColor: Colors.orange,
          onFirstButtonPressed: () {},
          onSecondButtonPressed: () {},
        );
      },
    );
  }

  static void showSuccessDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return CustomAlertDialog(
          title: "تم بنجاح",
          content: message,
          firstButtonText: "حسناً",
          secondButtonText: "إلغاء",
          backgroundColor: Colors.white,
          width: 300,
          height: 150,
          borderColor: TColors.primary,
          icon: Icons.task_alt_rounded,
          iconColor: TColors.primary,
          firstButtonBackgroundColor: TColors.primary,
          onFirstButtonPressed: () {},
          onSecondButtonPressed: () {},
        );
      },
    );
  }

  static void showImageSizeError(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return CustomAlertDialog(
          title: "حجم الصورة كبير جداً",
          content:
              "يجب أن لا يتجاوز حجم الصورة 3 ميجابايت. يرجى اختيار صور أصغر.",
          firstButtonText: "حسناً",
          secondButtonText: "إلغاء",
          backgroundColor: Colors.white,
          width: 300,
          height: 150,
          borderColor: Colors.orange,
          icon: Icons.image_outlined,
          iconColor: Colors.orange,
          firstButtonBackgroundColor: Colors.orange,
          onFirstButtonPressed: () {},
          onSecondButtonPressed: () {},
        );
      },
    );
  }

  // ==================== معالجة الأخطاء المشتركة ====================
  static Future<void> handleRegistrationErrors(
    BuildContext context,
    Future<dynamic> Function() registrationFunction, {
    required VoidCallback onSuccess,
    bool isFarmer = false,
  }) async {
    try {
      final response = await registrationFunction().timeout(
        Duration(seconds: 30),
      );

      if (response['success'] == true) {
        onSuccess();
      } else {
        if (response['statusCode'] == 409) {
          RegistrationUtils.showEmailExistsError(context);
        } else if (response['statusCode'] == 413 && isFarmer) {
          RegistrationUtils.showImageSizeError(context);
        } else {
          RegistrationUtils.showServerErrorDialog(
            context,
            () => handleRegistrationErrors(
              context,
              registrationFunction,
              onSuccess: onSuccess,
              isFarmer: isFarmer,
            ),
          );
        }
      }
    } on SocketException {
      RegistrationUtils.showNetworkErrorDialog(
        context,
        () => handleRegistrationErrors(
          context,
          registrationFunction,
          onSuccess: onSuccess,
          isFarmer: isFarmer,
        ),
      );
    } on TimeoutException {
      RegistrationUtils.showTimeoutErrorDialog(
        context,
        () => handleRegistrationErrors(
          context,
          registrationFunction,
          onSuccess: onSuccess,
          isFarmer: isFarmer,
        ),
      );
    } on HttpException {
      RegistrationUtils.showServerErrorDialog(
        context,
        () => handleRegistrationErrors(
          context,
          registrationFunction,
          onSuccess: onSuccess,
          isFarmer: isFarmer,
        ),
      );
    } catch (e) {
      RegistrationUtils.showConnectionErrorDialog(
        context,
        () => handleRegistrationErrors(
          context,
          registrationFunction,
          onSuccess: onSuccess,
          isFarmer: isFarmer,
        ),
      );
    }
  }

  // ==================== دوال تسجيل الدخول ====================
  static Map<String, dynamic>?
  currentUserData; // لتخزين بيانات المستخدم بعد التسجيل

  static bool validateLoginInputs(
    String email,
    String password,
    BuildContext context,
  ) {
    if (email.isEmpty || password.isEmpty) {
      showLoginDialog(
        context,
        title: "خطأ في المدخلات",
        message: "جميع الحقول مطلوبة",
        icon: Icons.error_outline,
        color: Colors.red,
      );
      return false;
    }

    // التحقق من طول كلمة المرور
    if (password.length < 7) {
      showLoginDialog(
        context,
        title: "خطأ في كلمة المرور",
        message: "كلمة المرور يجب أن تكون 7 أحرف على الأقل",
        icon: Icons.lock_outline,
        color: Colors.orange,
      );
      return false;
    }

    if (!validateEmail(email, context)) return false;

    return true;
  }

  static Future<void> handleLoginProcess({
    required BuildContext context,
    required String email,
    required String password,
    required String loginEndpoint,
    required Future<void> Function(Map<String, dynamic>) onSuccess,
  }) async {
    if (!validateLoginInputs(email, password, context)) return;

    try {
      final response = await http
          .post(
            Uri.parse(loginEndpoint),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(Duration(seconds: 30));

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        currentUserData = responseData;
        await onSuccess(responseData);
        String userName =
            responseData['message'] ?? 'مستخدم'; // استخراج اسم المستخدم

        showLoginSuccess(context, "تم تسجيل الدخول بنجاح", "مرحبًا: $userName");
      } else {
        handleLoginErrorResponse(context, response);
      }
    } on SocketException {
      showNetworkErrorDialog(
        context,
        () => handleLoginProcess(
          context: context,
          email: email,
          password: password,
          loginEndpoint: loginEndpoint,
          onSuccess: onSuccess,
        ),
      );
    } on TimeoutException {
      showTimeoutErrorDialog(
        context,
        () => handleLoginProcess(
          context: context,
          email: email,
          password: password,
          loginEndpoint: loginEndpoint,
          onSuccess: onSuccess,
        ),
      );
    } catch (e) {
      showLoginDialog(
        context,
        title: "خطأ غير متوقع",
        message: e.toString(),
        icon: Icons.warning,
        color: Colors.orange,
      );
    }
  }

  static void handleLoginErrorResponse(
    BuildContext context,
    http.Response response,
  ) {
    final responseData = jsonDecode(response.body);
    final message = responseData['message'] ?? 'حدث خطأ أثناء تسجيل الدخول';
    final statusCode = response.statusCode;

    // أضف هنا عبارات التتبع للتصحيح
    debugPrint('======= Login Error Response =======');
    debugPrint('Full Response: $responseData');
    debugPrint('Role ID: ${responseData['role_id']}');
    debugPrint('Status Code: $statusCode');
    debugPrint('Message: $message');
    debugPrint('====================================');

    debugPrint('Server Response: $responseData'); // للتتبع

    // التحقق أولاً من role_id إذا كان موجوداً في الـ response
    if (responseData.containsKey('role_id')) {
      final roleId = responseData['role_id'];
      if (roleId == 1 || roleId == 2) {
        _showWebLoginRequiredDialog(
          context,
          'عذراً يرجى الذهاب إلى صفحة الويب وتسجيل الدخول لتستمتع بلوحة التحكم الخاصه بك',
        );
        return;
      }
    }

    // ثم التحقق من محتوى الرسالة
    if (message.contains('الويب') || message.contains('لوحة التحكم')) {
      _showWebLoginRequiredDialog(context, message);
      return;
    }

    // باقي حالات الأخطاء
    if (message.contains('تم ايقاف حسابك')) {
      _showAccountSuspendedDialog(context, message);
    } else if (message.contains('قيد المراجعة')) {
      _showAccountPendingDialog(context, message);
    } else if (message.contains('كلمة المرور غير صحيحة') ||
        message.contains('البريد الإلكتروني غير موجود')) {
      _showAuthErrorDialog(context, message);
    } else if (statusCode == 422) {
      _showValidationErrorDialog(context, responseData['errors']);
    } else {
      _showGenericErrorDialog(context, message, statusCode);
    }
  }

  // ============ دوال مساعدة للرسائل المخصصة ============
  static void _showWebLoginRequiredDialog(
    BuildContext context,
    String message,
  ) {
    showDialog(
      context: context,
      builder:
          (context) => CustomAlertDialog(
            title: "يتطلب الدخول من الويب",
            content: message,
            firstButtonText: "حسناً",
            secondButtonText: "الذهاب للويب",
            backgroundColor: Colors.white,
            width: 320,
            height: 180,
            borderColor: Colors.green[900],
            icon: Icons.public,
            iconColor: Colors.green[900],
            firstButtonBackgroundColor: Colors.green[900],
            onFirstButtonPressed: () {},
            onSecondButtonPressed: () {
              launchWebDashboard(context);
            },
          ),
    );
  }

  static void _showAccountSuspendedDialog(
    BuildContext context,
    String message,
  ) {
    showDialog(
      context: context,
      builder:
          (context) => CustomAlertDialog(
            title: "حساب موقف",
            content: message,
            firstButtonText: "حسناً",
            secondButtonText: "الاتصال بالدعم",
            backgroundColor: Colors.white,
            width: 320,
            height: 180,
            borderColor: Colors.red,
            icon: Icons.block,
            iconColor: Colors.red,
            firstButtonBackgroundColor: Colors.red,
            autoPop: false,
            onFirstButtonPressed: () {
              Navigator.pop(context);
            },
            onSecondButtonPressed: () {
              Navigator.pop(context);
              ContactSupportDialog.show(context);
            },
          ),
    );
  }

  static void _showAccountPendingDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder:
          (context) => CustomAlertDialog(
            title: "قيد المراجعة",
            content: message,
            firstButtonText: "حسناً",
            backgroundColor: Colors.white,
            width: 300,
            height: 160,
            borderColor: Colors.orange,
            icon: Icons.access_time,
            iconColor: Colors.orange,
            firstButtonBackgroundColor: Colors.orange,
            onFirstButtonPressed: () {},
            secondButtonText: 'الغاء',
          ),
    );
  }

  static void _showAuthErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder:
          (context) => CustomAlertDialog(
            title: "خطأ في الدخول",
            content: message,
            firstButtonText: "حسناً",
            secondButtonText: "الغاء",
            backgroundColor: Colors.white,
            width: 320,
            height: 180,
            borderColor: Colors.orange,
            icon: Icons.lock_outline,
            iconColor: Colors.orange,
            firstButtonBackgroundColor: Colors.orange,
            onFirstButtonPressed: () {},
            onSecondButtonPressed: () {},
          ),
    );
  }

  static void _showValidationErrorDialog(BuildContext context, dynamic errors) {
    final errorMessage = _formatValidationErrors(errors);
    showDialog(
      context: context,
      builder:
          (context) => CustomAlertDialog(
            title: "خطأ",
            content: errorMessage,
            firstButtonText: "حسناً",
            backgroundColor: Colors.white,
            width: 300,
            height: 180,
            borderColor: Colors.blue,
            icon: Icons.error_outline,
            iconColor: Colors.blue,
            firstButtonBackgroundColor: Colors.blue,
            onFirstButtonPressed: () {},
            secondButtonText: 'الغاء',
          ),
    );
  }

  static void _showGenericErrorDialog(
    BuildContext context,
    String message,
    int statusCode,
  ) {
    showDialog(
      context: context,
      builder:
          (context) => CustomAlertDialog(
            title: "خطأ (${statusCode})",
            content: message,
            firstButtonText: "حسناً",
            backgroundColor: Colors.white,
            width: 300,
            height: 160,
            borderColor: Colors.red,
            icon: Icons.warning,
            iconColor: Colors.red,
            firstButtonBackgroundColor: Colors.red,
            onFirstButtonPressed: () {},
            secondButtonText: 'الغاء',
          ),
    );
  }

  // دالة مساعدة لعرض دايالوج تسجيل الدخول
  static void showLoginDialog(
    BuildContext context, {
    required String title,
    required String message,
    required IconData icon,
    required Color color,
    List<DialogAction> actions = const [],
  }) {
    showDialog(
      context: context,
      builder:
          (context) => CustomAlertDialog(
            title: title,
            content: message,
            firstButtonText: "حسناً",
            secondButtonText: actions.isNotEmpty ? actions[0].text : "إلغاء",
            backgroundColor: Colors.white,
            width: 300,
            height: actions.isNotEmpty ? 200 : 150,
            borderColor: color,
            icon: icon,
            iconColor: color,
            firstButtonBackgroundColor: color,
            onFirstButtonPressed: () {},
            onSecondButtonPressed:
                actions.isNotEmpty ? actions[0].onPressed : () {},
          ),
    );
  }

  static void showLoginSuccess(
    BuildContext context,
    String message,
    String userName,
  ) {
    showDialog(
      context: context,
      builder:
          (context) => CustomAlertDialog(
            title: "نجاح",
            content: "$message\n $userName",
            firstButtonText: "حسناً",
            backgroundColor: Colors.white,
            width: 300,
            height: 150,
            borderColor: TColors.primary,
            icon: Icons.check_circle,
            iconColor: TColors.primary,
            firstButtonBackgroundColor: TColors.primary,
            onFirstButtonPressed: () {},
            secondButtonText: 'الغاء',
          ),
    );
  }

  // ============ دوال مساعدة ============
  static String _formatValidationErrors(Map<String, dynamic> errors) {
    String result = "يوجد أخطاء في المدخلات:\n";
    errors.forEach((key, value) {
      result += "- ${value.join('\n- ')}\n";
    });
    return result;
  }

  static Future<void> launchWebDashboard(BuildContext context) async {
    const url = '${ApiConstants.ApiWeb}/login'; // استبدل بالرابط الفعلي
    try {
      if (await canLaunch(url)) {
        await launch(
          url,
          forceSafariVC: false, // لإظهار المتصفح بدلاً من WebView
          forceWebView: false,
        );
      } else {
        showLoginDialog(
          context,
          title: "خطأ",
          message: "تعذر فتح المتصفح",
          icon: Icons.error,
          color: Colors.red,
        );
      }
    } catch (e) {
      showLoginDialog(
        context,
        title: "خطأ",
        message: "حدث خطأ: ${e.toString()}",
        icon: Icons.error,
        color: Colors.red,
      );
    }
  }
}
