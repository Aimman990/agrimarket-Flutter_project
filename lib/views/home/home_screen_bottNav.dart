import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:agrimarket/views/cart/cart_screen.dart';
import 'package:agrimarket/views/constants/api_constants.dart';
import 'package:agrimarket/views/constants/colors.dart';
import 'package:agrimarket/views/home/widget/main_page.dart';
import 'package:agrimarket/views/login/ContactSupportPage.dart';
import 'package:agrimarket/views/profile/account.dart';
import 'package:agrimarket/views/widgets/custom_widget/calertdialog.dart';
import 'package:agrimarket/views/widgets/custom_widget/cbutton.dart';
import 'package:agrimarket/views/widgets/custom_widget/cmsg.dart';
import 'package:flutter/material.dart';
import '../favorite/favorite_screen.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int selectedTabIndex = 0;
  int? userRoleId;
  Timer? countdownTimer;
  Duration? remainingTime;
  bool _isCheckingRole = false;
  bool _isRestarting = false;
  double _restartProgress = 0;
  DateTime? _blockEndTime;

  // مدة الإيقاف
  final Duration blockDuration = Duration(seconds: 20);

  final List<Widget> _pages = [
    MainPage(),
    FavoritesPage(),
    CartPage(),
    UserProfile(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    print("Initializing block status...");
    _initializeBlockStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    countdownTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      print("App resumed. Re-initializing block status...");
      _initializeBlockStatus();
    }
  }

  Future<void> _initializeBlockStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final storedBlockEnd = prefs.getString('block_end_time');
    final storedRoleId = prefs.getInt('role_id');

    print("Stored block end time: $storedBlockEnd");
    print("Stored role ID: $storedRoleId");

    if (storedBlockEnd != null) {
      _blockEndTime = DateTime.parse(storedBlockEnd);
      final now = DateTime.now();

      print("Current time: $now");
      print("Block end time: $_blockEndTime");

      if (_blockEndTime!.isAfter(now)) {
        // الوقت لم ينتهِ بعد
        setState(() {
          remainingTime = _blockEndTime!.difference(now);
          userRoleId = 4;
        });
        print(
          "Remaining time initialized: ${remainingTime!.inSeconds} seconds",
        );
        _startCountdown(_blockEndTime!);
      } else {
        // انتهى الوقت
        print("Block time has expired. Removing block_end_time...");
        await prefs.remove('block_end_time');
        await _unblockUser();
      }
    }

    _checkUserRole();
  }

  Future<void> _checkUserRole() async {
    if (_isCheckingRole) return;
    _isCheckingRole = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('user_token');
      final userId = prefs.getInt('user_id');

      if (userId == null || token == null) {
        final storedRoleId = prefs.getInt('role_id');
        if (mounted) {
          setState(() {
            userRoleId = storedRoleId;
          });
        }
        return;
      }

      final response = await http
          .get(
            Uri.parse('${ApiConstants.ApiUrl}/customers/$userId'),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        final userData = jsonDecode(response.body);
        final serverRoleId = userData['role_id'];
        final serverStatus = userData['status'] ?? 'active';

        await prefs.setInt('role_id', serverRoleId);

        if (serverRoleId == 3 && serverStatus == 'active') {
          // إزالة وقت الحظر إذا كان المستخدم نشطًا
          await prefs.remove('block_end_time');
          if (mounted) {
            setState(() {
              userRoleId = 3;
              remainingTime = null;
              _blockEndTime = null;
            });
          }
        } else if (serverRoleId == 4) {
          // التحقق مما إذا كان هناك وقت حظر مخزن بالفعل
          final storedBlockEnd = prefs.getString('block_end_time');
          DateTime blockEndTime;

          if (storedBlockEnd != null) {
            // استخدام القيمة المخزنة إذا كانت موجودة
            blockEndTime = DateTime.parse(storedBlockEnd);
          } else {
            // إنشاء وقت حظر جديد إذا لم يكن هناك قيمة مخزنة
            blockEndTime = DateTime.now().add(blockDuration);
            await prefs.setString(
              'block_end_time',
              blockEndTime.toIso8601String(),
            );
          }

          // تحديث حالة المستخدم والمؤقت
          if (mounted) {
            setState(() {
              userRoleId = 4;
              _blockEndTime = blockEndTime;
              remainingTime = blockEndTime.difference(DateTime.now());
            });
          }

          // بدء العد التنازلي
          _startCountdown(blockEndTime);
        }
      } else {
        throw Exception('Failed to load user data: ${response.statusCode}');
      }
    } on SocketException {
      if (mounted) {
        CustomMessage.show(context, message: 'تحقق من اتصالك بالإنترنت');
      }
    } on TimeoutException {
      if (mounted) {
        CustomMessage.show(context, message: 'استغرقت العملية وقتاً طويلاً');
      }
    } catch (e) {
      print('Error checking user role: $e');
      if (mounted) {
        CustomMessage.show(
          context,
          message: 'حدث خطأ أثناء التحقق من صلاحية الحساب',
        );
      }
    } finally {
      _isCheckingRole = false;
    }
  }

  void _startCountdown(DateTime endTime) {
    countdownTimer?.cancel();
    print("Starting countdown with end time: $endTime");
    _updateRemainingTime(endTime);

    countdownTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      print("Updating remaining time...");
      _updateRemainingTime(endTime);
    });
  }

  void _updateRemainingTime(DateTime endTime) {
    final now = DateTime.now();
    final newRemainingTime = endTime.difference(now);

    print("Current time: $now");
    print("New remaining time: ${newRemainingTime.inSeconds} seconds");

    setState(() {
      remainingTime = newRemainingTime;
    });

    if (newRemainingTime.inSeconds <= 0) {
      countdownTimer?.cancel();
      setState(() {
        remainingTime = Duration.zero;
      });
      print("Countdown finished. Remaining time set to zero.");
    }
  }

  Future<void> _unblockUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id');
    final token = prefs.getString('user_token');

    if (userId == null) return;

    try {
      final response = await http.put(
        Uri.parse('${ApiConstants.ApiUrl}/customers/$userId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'role_id': 3, 'status': 'active'}),
      );

      if (response.statusCode == 200) {
        countdownTimer?.cancel();
        await prefs.setInt('role_id', 3);
        await prefs.remove('block_end_time');

        if (mounted) {
          setState(() {
            userRoleId = 3;
            remainingTime = null;
            _blockEndTime = null;
          });
        }
      } else {
        if (mounted) {
          CustomMessage.show(
            context,
            message: 'فشل في تحديث حالة الحساب: ${response.body}',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        CustomMessage.show(
          context,
          message: 'حدث خطأ أثناء محاولة تحديث الحساب: $e',
        );
      }
    }
  }

  void _startRestartProcess() {
    setState(() {
      _isRestarting = true;
      _restartProgress = 0;
    });

    Timer.periodic(Duration(milliseconds: 80), (timer) async {
      if (_restartProgress >= 100) {
        timer.cancel();
        // بدلاً من Restart.restartApp()
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => HomeScreen()),
          (Route<dynamic> route) => false,
        );
      } else {
        setState(() {
          _restartProgress += 1;
        });
      }
    });
  }

  void _showBlockedUserDialog() {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder:
          (context) => CustomAlertDialog(
            title: 'حساب موقف ',
            content:
                'تم إيقاف حسابك مؤقتاً بسبب نشاط مشبوه. سيتم إعادة تفعيل حسابك تلقائياً بعد انتهاء المده المحدده.',

            firstButtonText: "اتصل بالدعم",
            secondButtonText: "حسناً",
            backgroundColor: Colors.white,
            width: 320,
            height: 180,
            borderColor: TColors.warning,
            icon: Icons.timer,
            iconColor: TColors.warning,
            firstButtonBackgroundColor: TColors.warning,
            autoPop: false,
            onFirstButtonPressed: () {
              Navigator.pop(context);
              ContactSupportDialog.show(context);
            },
            onSecondButtonPressed: () => Navigator.pop(context),
          ),
    );
  }

  String _formatDuration(Duration duration) {
    if (duration.inDays > 0) {
      return '${duration.inDays} يوم ${duration.inHours.remainder(24)} ساعة';
    } else if (duration.inHours > 0) {
      return '${duration.inHours} ساعة ${duration.inMinutes.remainder(60)} دقيقة';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes} دقيقة ${duration.inSeconds.remainder(60)} ثانية';
    } else {
      return '${duration.inSeconds} ثانية';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isRestarting) {
      return _buildRestartScreen();
    }

    if (userRoleId == 4) {
      return _buildBlockedScreen();
    }

    return _buildNormalScreen();
  }

  Widget _buildRestartScreen() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              value: _restartProgress / 100,
              backgroundColor: Colors.grey[800],
              valueColor: AlwaysStoppedAnimation<Color>(TColors.primary),
              strokeWidth: 8,
            ),
            SizedBox(height: 20),
            Text(
              'جاري إعادة تشغيل التطبيق',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            SizedBox(height: 10),
            Text(
              '${_restartProgress.round()}%',
              style: TextStyle(color: Colors.white, fontSize: 24),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlockedScreen() {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 10),
                Icon(Icons.timer_off, size: 100, color: TColors.primary),
                SizedBox(height: 24),
                Text(
                  'حسابك موقف مؤقتاً',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: TColors.primary,
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'لقد تم إيقاف حسابك مؤقتاً بسبب نشاط مشبوه \n سيتم الغاء حضر حسابك بعد انقضاءالوقت.\n او يمكنك التواصل مع الدعم لأعاده تفعيل حسابك',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: TColors.secondry.withOpacity(0.6),
                  ),
                ),
                SizedBox(height: 16),
                if (remainingTime != null)
                  Text(
                    'الوقت المتبقي: ${_formatDuration(remainingTime!)}',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: TColors.error,
                    ),
                  ),
                SizedBox(height: 24),
                CustomButton(
                  borderRadius: 32,
                  title: ' عرض التفاصيل',
                  color: TColors.primary,
                  onPressed: _showBlockedUserDialog,
                ),
                if (remainingTime != null && remainingTime!.inSeconds <= 0) ...[
                  SizedBox(height: 300),
                  CustomButton(
                    borderRadius: 32,
                    title: ' إعادة تشغيل التطبيق الآن',
                    color: TColors.warning,
                    onPressed: () async {
                      await _unblockUser();
                      _startRestartProcess();
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNormalScreen() {
    return Scaffold(
      body: IndexedStack(index: selectedTabIndex, children: _pages),
      bottomNavigationBar: Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(32),
              topRight: Radius.circular(32),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          height: 80.0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home, Icons.home_outlined, 'الرئيسية', 0),
              _buildNavItem(
                Icons.favorite,
                Icons.favorite_border,
                'المفضلة',
                1,
              ),
              _buildNavItem(
                Icons.local_grocery_store,
                Icons.local_grocery_store_outlined,
                'السلة',
                2,
              ),
              _buildNavItem(
                Icons.account_circle,
                Icons.account_circle_outlined,
                'الحساب',
                3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    IconData selectedIcon,
    IconData unselectedIcon,
    String label,
    int index,
  ) {
    final isSelected = selectedTabIndex == index;
    return GestureDetector(
      onTap: () => setState(() => selectedTabIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        width: isSelected ? 80 : 70,
        height: isSelected ? 80 : 70,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.transparent,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? selectedIcon : unselectedIcon,
              color: isSelected ? TColors.primary : TColors.grey,
              size: isSelected ? 28.0 : 24.0,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? TColors.primary : TColors.grey,
                fontSize: isSelected ? 14.0 : 12.0,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
