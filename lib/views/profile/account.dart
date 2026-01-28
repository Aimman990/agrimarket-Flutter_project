import 'dart:io';
import 'dart:convert';
import 'package:agrimarket/controller/customer_controller.dart';
import 'package:agrimarket/views/Detailes/widget/button_det.dart';
import 'package:agrimarket/views/constants/sizes.dart';
import 'package:agrimarket/views/login/login.dart';
import 'package:agrimarket/views/login/registration_utils.dart';
import 'package:agrimarket/views/profile/privacy_policy_screen.dart';
import 'package:agrimarket/views/profile/terms_and_conditions_screen.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:agrimarket/views/constants/colors.dart';
import 'package:agrimarket/views/widgets/custom_widget/ccard.dart';
import 'package:agrimarket/views/widgets/custom_widget/cicons.dart';
import 'package:agrimarket/views/widgets/custom_widget/cinput_field.dart';
import 'package:agrimarket/views/widgets/custom_widget/cmsg.dart';
import 'package:agrimarket/views/widgets/custom_widget/ctext.dart';
import '../widgets/custom_widget/cbottom_sheet.dart';
import 'package:agrimarket/views/constants/api_constants.dart';
import 'package:agrimarket/views/widgets/custom_widget/calertdialog.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;

class UserProfile extends StatefulWidget {
  @override
  _UserProfileState createState() => _UserProfileState();
}

class _UserProfileState extends State<UserProfile> {
  // ---------------------- Controllers ----------------------
  final CustomerController _customerController = CustomerController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  // ---------------------- State Variables ----------------------
  XFile? _imageFile;
  String _userName = 'تحميل...';
  int _customerId = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeProfileData();
  }

  // ---------------------- Initialization Methods ----------------------
  Future<void> _initializeProfileData() async {
    try {
      await _loadUserPreferences();
      if (_customerId != 0) {
        await _loadCustomerDataFromServer();
      }
      await _loadProfileImage();
    } catch (e) {
      _handleError('فشل في تحميل البيانات الأولية', e);
    }
  }

  Future<void> _loadUserPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _customerId = prefs.getInt('user_id') ?? 0;
    _userName = prefs.getString('user_name') ?? 'اسم العميل';

    setState(() {
      _nameController.text = _userName;
      _phoneController.text = prefs.getString('phone') ?? '';
      _locationController.text = prefs.getString('location') ?? '';
      _emailController.text = prefs.getString('email') ?? '';
    });
  }

  Future<void> _loadCustomerDataFromServer() async {
    try {
      final customer = await _customerController.fetchCustomerById(_customerId);
      await _saveCustomerDataToPreferences(customer);

      setState(() {
        _userName = customer.customerName;
        _nameController.text = customer.customerName;
        _phoneController.text = customer.phone ?? '';
        _locationController.text = customer.location ?? '';
        _emailController.text = customer.email ?? '';
        _isLoading = false;
      });
    } catch (e) {
      _handleError('فشل في جلب بيانات السيرفر', e);
    }
  }

  Future<void> _saveCustomerDataToPreferences(dynamic customer) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', customer.customerName);
    await prefs.setString('phone', customer.phone ?? '');
    await prefs.setString('location', customer.location ?? '');
    await prefs.setString('email', customer.email ?? '');
  }

  // ---------------------- Image Handling ----------------------
  Future<void> _loadProfileImage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final imagePath = prefs.getString('imagePath');

      if (imagePath != null && await File(imagePath).exists()) {
        setState(() {
          _imageFile = XFile(imagePath);
        });
      }
    } catch (e) {
      print('Error loading profile image: $e');
    }
  }

  Future<void> _pickProfileImage() async {
    final pickedSource = await _showImageSourceSelection();
    if (pickedSource == null) return;

    try {
      final pickedFile = await ImagePicker().pickImage(source: pickedSource);
      if (pickedFile != null) {
        await _saveProfileImage(pickedFile);
        CustomMessage.show(context, message: 'تم تحديث الصورة بنجاح');
      }
    } catch (e) {
      _handleError('حدث خطأ أثناء اختيار الصورة', e);
    }
  }

  Future<ImageSource?> _showImageSourceSelection() async {
    return await showModalBottomSheet<ImageSource?>(
      context: context,
      isScrollControlled: true, // لتمكين التحكم في ارتفاع الـ Sheet
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(32), // زوايا منحنية في الأعلى
        ),
      ),
      builder: (context) => _buildImageSourceSelectionSheet(),
    );
  }

  Widget _buildImageSourceSelectionSheet() {
    return Directionality(
      textDirection: TextDirection.rtl,

      child: Container(
        child: SingleChildScrollView(
          // لجعل المحتوى قابلًا للتمرير
          child: Column(
            mainAxisSize:
                MainAxisSize.min, // لجعل الـ Column يأخذ الحد الأدنى من المساحة
            children: [
              SizedBox(height: 15), // لترك مساحة للإيقونة
              // المؤشر في الأعلى
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Container(
                  width: 60,
                  height: 5,
                  decoration: BoxDecoration(
                    color: TColors.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              _buildImageSourceSelectionHeader(),
              Divider(),
              _buildImageSourceOption(
                icon: Icons.camera,
                text: 'التقاط صورة من الكاميرا',
                source: ImageSource.camera,
              ),
              _buildImageSourceOption(
                icon: Icons.image,
                text: 'اختيار صورة من المعرض',
                source: ImageSource.gallery,
              ),
              SizedBox(height: 20), // لترك مساحة للإيقونة
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageSourceSelectionHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 20.0),
            child: CustomText(
              title: 'اختر مصدر الصورة',
              size: TSizes.fontSizeLg,
              weight: FontWeight.bold,
            ),
          ),
          SizedBox(width: 48), // لترك مساحة للإيقونة
          IconButton(
            icon: Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildImageSourceOption({
    required IconData icon,
    required String text,
    required ImageSource source,
  }) {
    return ListTile(
      leading: CustomIcon(icon: icon),
      title: CustomText(title: text),
      onTap: () => Navigator.pop(context, source),
    );
  }

  Future<void> _saveProfileImage(XFile pickedFile) async {
    final appDir = await getApplicationDocumentsDirectory();
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final savedImage = await File(
      pickedFile.path,
    ).copy('${appDir.path}/$fileName');

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('imagePath', savedImage.path);

    setState(() {
      _imageFile = XFile(savedImage.path);
    });
  }

  // ---------------------- Profile Management ----------------------
  Future<void> _updateProfile() async {
    if (!_validateProfileInputs()) return;

    try {
      setState(() => _isLoading = true);
      final updatedCustomer = await _performProfileUpdate();
      await _saveCustomerDataToPreferences(updatedCustomer);

      setState(() {
        _userName = _nameController.text;
        _isLoading = false;
      });

      CustomMessage.show(context, message: 'تم تحديث البيانات بنجاح');
      if (mounted) Navigator.pop(context);
    } catch (e) {
      _handleProfileUpdateError(e);
    }
  }

  bool _validateProfileInputs() {
    if (!RegistrationUtils.validateName(_nameController.text, context))
      return false;
    if (_emailController.text.isNotEmpty &&
        !RegistrationUtils.validateEmail(_emailController.text, context))
      return false;
    if (_phoneController.text.isNotEmpty &&
        !RegistrationUtils.validatePhone(_phoneController.text, context))
      return false;
    return true;
  }

  Future<dynamic> _performProfileUpdate() async {
    return await _customerController.updateCustomer(
      customerId: _customerId,
      customerName: _nameController.text,
      phone: _phoneController.text,
      email: _emailController.text,
      location: _locationController.text,
    );
  }

  void _handleProfileUpdateError(dynamic e) {
    setState(() => _isLoading = false);
    RegistrationUtils.handleRegistrationErrors(
      context,
      _performProfileUpdate,
      onSuccess: () {
        CustomMessage.show(context, message: 'تم تحديث البيانات بنجاح');
        if (mounted) Navigator.pop(context);
      },
    );
  }

  // ---------------------- Account Management ----------------------
  Future<void> _deleteAccount() async {
    try {
      setState(() => _isLoading = true);
      await _customerController.deleteCustomer(_customerId);
      await _clearUserData();
      _navigateToLoginScreen();
      CustomMessage.show(context, message: 'تم حذف الحساب بنجاح');
    } catch (e) {
      _handleError('حدث خطأ أثناء حذف الحساب', e);
    }
  }

  Future<void> _logout() async {
    try {
      await _clearUserData();
      _navigateToLoginScreen();
    } catch (e) {
      _handleError('حدث خطأ أثناء تسجيل الخروج', e);
    }
  }

  Future<void> _clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_token');
    await prefs.remove('user_id');
    await prefs.remove('role_id');
    await prefs.remove('user_name');
    await prefs.remove('imagePath');
    await prefs.setBool('is_logged_in', false);
  }

  void _navigateToLoginScreen() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }

  // ---------------------- Feedback & Support ----------------------
  Future<void> _sendFeedback({
    required String name,
    required String type,
    required String description,
  }) async {
    try {
      setState(() => _isLoading = true);
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('user_id');
      final token = prefs.getString('user_token');

      if (userId == null || token == null) {
        throw Exception('يجب تسجيل الدخول أولاً');
      }

      final response = await http.post(
        Uri.parse('${ApiConstants.ApiUrl}/complaints-and-suggestions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'name': name,
          'type': type,
          'description': description,
          'submitted_by_id': userId,
        }),
      );

      if (response.statusCode == 201) {
        CustomMessage.show(context, message: 'تم إرسال $type بنجاح');
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'فشل في إرسال $type');
      }
    } catch (e) {
      throw Exception('حدث خطأ: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showFeedbackForm() {
    final _formKey = GlobalKey<FormState>();
    final _nameController = TextEditingController();
    final _descriptionController = TextEditingController();
    String _selectedType = 'اقتراح';

    CustomModalBottomSheet.show(
      context,
      title: "الشكاوى والاقتراحات",
      content: _buildFeedbackFormContent(
        _formKey,
        _nameController,
        _descriptionController,
        _selectedType,
        (String newType) => _selectedType = newType,
      ),
    );
  }

  Widget _buildFeedbackFormContent(
    GlobalKey<FormState> formKey,
    TextEditingController nameController,
    TextEditingController descriptionController,
    String selectedType,
    Function(String) onTypeChanged,
  ) {
    return Form(
      key: formKey,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            SizedBox(height: 20),
            _buildFeedbackNameField(nameController),
            SizedBox(height: 20),
            _buildFeedbackTypeSelector(selectedType, onTypeChanged),
            SizedBox(height: 20),
            _buildFeedbackDescriptionField(descriptionController),
            SizedBox(height: 30),
            _buildFeedbackSubmitButton(
              formKey,
              nameController,
              selectedType,
              descriptionController,
            ),
            SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedbackNameField(TextEditingController controller) {
    return CustomInputField(
      labelText: "الاسم",
      icon: Icons.chat_outlined,
      controller: controller,
      width: double.infinity,
      height: 70,
      hintText: "مثال للأسم:أضافة ميزة المشاركة",
    );
  }

  Widget _buildFeedbackTypeSelector(
    String selectedType,
    Function(String) onTypeChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            "اختر نوع الرسالة:",
            style: TextStyle(
              fontFamily: 'ar',
              color: TColors.secondry,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(height: 8),
        Container(
          height: 60,
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            border: Border.all(color: TColors.primary),
            borderRadius: BorderRadius.circular(32),
            color: TColors.primary.withOpacity(0.1),
          ),
          child: DropdownButtonFormField<String>(
            value: selectedType,
            decoration: InputDecoration(
              border: InputBorder.none,
              prefix: SizedBox(width: 20),
            ),
            items:
                ['شكوى', 'اقتراح', 'بلاغ', 'استفسار']
                    .map(
                      (type) => DropdownMenuItem<String>(
                        value: type,
                        child: Center(
                          child: Text(
                            type,
                            style: TextStyle(
                              fontFamily: 'ar',
                              color: TColors.secondry,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
            onChanged: (String? value) {
              onTypeChanged(value!);
              FocusScope.of(context).requestFocus(FocusNode());
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFeedbackDescriptionField(TextEditingController controller) {
    return CustomInputField(
      labelText: "الوصف",
      icon: Icons.description,
      controller: controller,
      width: double.infinity,
      height: 120,
      maxLines: 3,
      hintText:
          'مثال للوصف :اقترح ان يتم اضافة ميزة مشاركة المنتج للاصدقاء في التحديث القادم',
      validator: (value) {
        if (value == null || value.isEmpty) return 'يرجى كتابة الوصف';
        if (value.length < 10) return 'الوصف يجب أن يكون على الأقل 10 أحرف';
        return null;
      },
    );
  }

  Widget _buildFeedbackSubmitButton(
    GlobalKey<FormState> formKey,
    TextEditingController nameController,
    String type,
    TextEditingController descriptionController,
  ) {
    return CustomButtonDetailes(
      height: 70,
      width: double.infinity,
      bakcolor: TColors.primary,
      text: 'إرسال',
      icon: Icons.send,
      onPressed: () async {
        if (formKey.currentState!.validate()) {
          try {
            await _sendFeedback(
              name: nameController.text,
              type: type,
              description: descriptionController.text,
            );

            Navigator.pop(context);
            _showFeedbackSuccessDialog(type);
          } catch (e) {
            CustomMessage.show(
              context,
              message: "حدث خطأ أثناء الإرسال: ${e.toString()}",
            );
          }
        } else {
          CustomMessage.show(
            context,
            message: "يرجى ملء جميع الحقول المطلوبة.",
          );
        }
      },
    );
  }

  void _showFeedbackSuccessDialog(String type) {
    showDialog(
      context: context,
      builder:
          (context) => CustomAlertDialog(
            title: type,
            content: "تم استلام $type بنجاح شكر لك.",
            firstButtonText: "حسناً",
            secondButtonText: "إلغاء",
            backgroundColor: Colors.white,
            width: 320,
            height: 180,
            borderColor: Colors.green,
            icon: Icons.check_circle,
            iconColor: Colors.green,
            firstButtonBackgroundColor: Colors.green,
            autoPop: false,
            onFirstButtonPressed: () => Navigator.pop(context),
            onSecondButtonPressed: () => Navigator.pop(context),
          ),
    );
  }

  // ---------------------- App Information ----------------------
  void _showAboutApp() {
    CustomModalBottomSheet.show(
      context,
      title: "عن تطبيق خيراتي",
      content: SingleChildScrollView(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 10),
                _buildAppDescription(),
                _buildAppSection("رؤيتنا:", [
                  "تسهيل وصول المنتجات الزراعية للمستهلك بجودة عالية وسعر مناسب",
                  "دعم المزارعين المحليين وتمكينهم من بيع منتجاتهم مباشرة",
                  "توفير وقت وجهد العملاء في البحث عن المنتجات الطازجة",
                ]),
                _buildAppSection("مميزات التطبيق:", [
                  "عرض متنوع للمنتجات الزراعية الطازجة",
                  "واجهة سهلة الاستخدام وبسيطة",
                  "إمكانية التواصل المباشر مع المزارع",
                  "تحديثات يومية للعروض والمنتجات",
                ]),
                _buildAppSection("كيفية الاستخدام:", [
                  "1. تصفح المنتجات المتاحة",
                  "2. اختر المنتجات المطلوبة",
                  "3. تواصل مع المزارع لترتيب الاستلام",
                ]),
                _buildAppSection("ملاحظات هامة:", [
                  "التطبيق لا يوفر خدمة التوصيل - الاستلام من المزارع مباشرة",
                  "الأسعار قابلة للتغيير حسب الموسم والكمية",
                  "نحن لا نتحمل مسؤولية جودة المنتجات بعد الاستلام",
                ]),
                _buildAppVersion(),
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppDescription() {
    return CustomText(
      title:
          "تطبيق خيراتي هو منصة إلكترونية متكاملة تهدف إلى ربط المزارعين والموردين بالعملاء مباشرة، لتوفير المنتجات الزراعية الطازجة بأفضل الأسعار.",
      size: TSizes.fontSizeMd,
    );
  }

  Widget _buildAppSection(String title, List<String> items) {
    return Column(
      children: [
        SizedBox(height: 15),
        CustomText(
          title: title,
          size: TSizes.fontSizeMd,
          weight: FontWeight.bold,
          color: TColors.primary,
        ),
        ...items.map((item) => _buildFeatureItem(item)),
      ],
    );
  }

  Widget _buildAppVersion() {
    return Column(
      children: [
        SizedBox(height: 15),
        Center(
          child: CustomText(
            title: "إصدار التطبيق: 1.1.0",
            size: TSizes.fontSizeSm,
            color: TColors.secondry,
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomIcon(
            icon: Icons.check_circle,
            color: TColors.success,
            size: 20,
          ),
          SizedBox(width: 8),
          Expanded(child: CustomText(title: text, size: TSizes.fontSizeMd)),
        ],
      ),
    );
  }

  // ---------------------- Sharing ----------------------

  void _shareApp() {
    CustomModalBottomSheet.show(
      context,
      title: "مشاركة التطبيق",
      content: SingleChildScrollView(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: CustomText(
                  title: "شارك التطبيق مع أصدقائك وساعدنا في النمو",
                  size: TSizes.fontSizeMd,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildShareOption(Icons.message, "رسالة", () {
                    _launchUrl("sms:?body=تحميل تطبيق خيراتي من الرابط: ...");
                  }),
                  _buildShareOption(Icons.email, "بريد", () {
                    _launchUrl(
                      "mailto:?subject=تطبيق خيراتي&body=تحميل التطبيق من الرابط: ...",
                    );
                  }),
                  _buildShareOption(Icons.share, "مشاركة", () {
                    _shareViaOtherApps();
                  }),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // دالة المشاركة عبر التطبيقات الأخرى
  Future<void> _shareViaOtherApps() async {
    try {
      final String appLink =
          '${ApiConstants.ApiWeb}/login'; // رابط تحميل التطبيق
      final String message =
          "قم بتحميل تطبيق خيراتي الآن واستمتع بتجربة تسوق مريحة ! \n$appLink"; // النص الذي سيتم مشاركته
      await Share.share(message);
    } catch (e) {
      print('Error sharing: $e');
      // يمكنك عرض رسالة خطأ للمستخدم إذا لزم الأمر
    }
  }

  Widget _buildShareOption(IconData icon, String text, VoidCallback onTap) {
    return Column(
      children: [
        IconButton(
          icon: Icon(icon, size: 30, color: TColors.primary),
          onPressed: onTap,
        ),
        CustomText(title: text),
      ],
    );
  }

  Future<void> _launchUrl(String url) async {
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      CustomMessage.show(context, message: "لا يمكن فتح الرابط");
    }
  }

  // ---------------------- Development Team ----------------------
  void _showDevelopmentTeam() {
    CustomModalBottomSheet.show(
      context,
      title: "مطور التطبيق",
      content: SingleChildScrollView(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20),
              _buildTeamMember("سهيل عزير ناشر", Icons.developer_mode),
              _buildTeamMember("احمد عبدوه الهجري", Icons.developer_mode),
              _buildTeamMember("ايمن الذرحاني", Icons.developer_mode),
              _buildTeamMember("رشاد انور علي", Icons.developer_mode),
              _buildTeamMember("سليم نجيب الصباحي", Icons.developer_mode),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTeamMember(String name, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Row(
        children: [
          Icon(icon, color: TColors.primary, size: 38),
          SizedBox(width: 10),
          CustomText(title: name, size: TSizes.fontSizeMd),
        ],
      ),
    );
  }

  // ---------------------- Settings ----------------------
  void _showSettings() {
    CustomModalBottomSheet.show(
      context,
      title: "الاعدادات",
      content: SingleChildScrollView(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20),
              _buildSettingsOption(
                icon: Icons.privacy_tip,
                text: "سياسة الخصوصية",
                screen: PrivacyPolicyScreen(),
              ),
              _buildSettingsOption(
                icon: Icons.description,
                text: "الشروط والأحكام",
                screen: TermsAndConditionsScreen(),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsOption({
    required IconData icon,
    required String text,
    required Widget screen,
  }) {
    return ListTile(
      leading: Icon(icon, color: TColors.primary),
      title: CustomText(title: text),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => screen),
        );
      },
    );
  }

  // ---------------------- Edit Profile ----------------------
  void _showEditProfile() {
    CustomModalBottomSheet.show(
      context,
      title: "تعديل البيانات",
      content: Column(
        children: [
          _buildEditProfileField(
            label: "الاسم الكامل",
            icon: Icons.person,
            controller: _nameController,
            type: TextInputType.name,
          ),
          SizedBox(height: 15),
          _buildEditProfileField(
            label: "رقم الهاتف",
            icon: Icons.phone,
            controller: _phoneController,
            type: TextInputType.phone,
            maxLength: 9,
          ),
          SizedBox(height: 15),
          _buildEditProfileField(
            label: "الموقع",
            icon: Icons.location_on,
            controller: _locationController,
          ),
          SizedBox(height: 15),
          _buildEditProfileField(
            label: "البريد الإلكتروني",
            icon: Icons.email,
            controller: _emailController,
            type: TextInputType.emailAddress,
          ),
          SizedBox(height: 30),
          _buildSaveProfileButton(),
          SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildEditProfileField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    TextInputType? type,
    int? maxLength,
  }) {
    return CustomInputField(
      labelText: label,
      icon: icon,
      controller: controller,
      width: double.infinity,
      height: 70,
      keyboardType: type,
      maxLength: maxLength,
    );
  }

  Widget _buildSaveProfileButton() {
    return CustomButtonDetailes(
      height: 70,
      width: double.infinity,
      bakcolor: TColors.primary,
      text: 'حفظ البيانات',
      icon: Icons.save,
      onPressed: _updateProfile,
    );
  }

  // ---------------------- Account Actions ----------------------
  void _showDeleteAccountConfirmation() {
    _showConfirmationDialog(
      title: "حذف الحساب",
      content:
          "هل أنت متأكد أنك تريد حذف حسابك؟ هذه العملية لا يمكن التراجع عنها.",
      icon: Icons.delete,
      iconColor: TColors.error,
      borderColor: TColors.error,
      buttonColor: TColors.error,
      action: _deleteAccount,
    );
  }

  void _showLogoutConfirmation() {
    _showConfirmationDialog(
      title: "تسجيل الخروج",
      content: "هل أنت متأكد أنك تريد تسجيل الخروج؟",
      icon: Icons.logout,
      iconColor: Colors.redAccent,
      borderColor: Colors.redAccent,
      buttonColor: Colors.redAccent,
      action: _logout,
    );
  }

  void _showConfirmationDialog({
    required String title,
    required String content,
    required IconData icon,
    required Color iconColor,
    required Color borderColor,
    required Color buttonColor,
    required Function action,
  }) {
    showDialog(
      context: context,
      builder:
          (context) => CustomAlertDialog(
            title: title,
            content: content,
            firstButtonText: "تأكيد",
            secondButtonText: "إلغاء",
            backgroundColor: Colors.white,
            width: 320,
            height: 180,
            borderColor: borderColor,
            icon: icon,
            iconColor: iconColor,
            firstButtonBackgroundColor: buttonColor,
            autoPop: false,
            onFirstButtonPressed: () {
              Navigator.pop(context);
              action();
            },
            onSecondButtonPressed: () => Navigator.pop(context),
          ),
    );
  }

  // ---------------------- Profile Cards ----------------------
  Widget _buildProfileCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    Color? titleColor,
    Color? subtitleColor,
    Color? leftIconColor,
    Color? rightIconColor,
  }) {
    return CustomCard(
      title: title,
      icon: icon,
      subtitle: subtitle,
      onTap: onTap,
      titleColor:
          titleColor ??
          TColors.secondry, // اللون الافتراضي إذا كان titleColor هو null
      subtitleColor:
          subtitleColor ??
          TColors.grey, // اللون الافتراضي إذا كان subtitleColor هو null
      leftIconColor:
          leftIconColor ??
          TColors.primary, // اللون الافتراضي إذا كان leftIconColor هو null
      rightIconColor:
          rightIconColor ??
          TColors.secondry, // اللون الافتراضي إذا كان rightIconColor هو null
    );
  }

  // ---------------------- Profile Header ----------------------
  Widget _buildProfileHeader() {
    return Column(
      children: [
        SizedBox(height: 20),
        _buildProfileImage(),
        const SizedBox(height: 10),
        _buildProfileName(),
        SizedBox(height: 20),
      ],
    );
  }

  Widget _buildProfileImage() {
    return GestureDetector(
      onTap: _pickProfileImage,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: TColors.primary, width: 4),
            ),
            child: CircleAvatar(
              backgroundColor: TColors.secondry,
              radius: 70,
              backgroundImage:
                  _imageFile == null
                      ? AssetImage('assets/images/logoo.png')
                      : FileImage(File(_imageFile!.path)) as ImageProvider,
            ),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: Container(
              height: 30,
              width: 30,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: TColors.primary,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.edit, size: 24, color: TColors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileName() {
    return CustomText(
      title: _userName,
      size: TSizes.fontSizeXl,
      color: TColors.primary,
    );
  }

  // ---------------------- App Bar ----------------------
  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: Size.fromHeight(60.0),
      child: Container(
        decoration: BoxDecoration(
          color: TColors.primary,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(32),
            bottomRight: Radius.circular(32),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: AppBar(
            centerTitle: true,
            title: CustomText(title: "الحساب", size: TSizes.fontSizeXl + 5),
            leading: const Padding(
              padding: EdgeInsets.only(left: 16.0, bottom: 4, top: 4),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
        ),
      ),
    );
  }

  // ---------------------- Error Handling ----------------------
  void _handleError(String message, dynamic error) {
    setState(() => _isLoading = false);
    CustomMessage.show(context, message: '$message: ${error.toString()}');
  }

  // ---------------------- Main Build Method ----------------------
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: _buildAppBar(),
        body:
            _isLoading
                ? Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Center(
                    child: Column(
                      children: [
                        _buildProfileHeader(),
                        _buildProfileCard(
                          title: "تعديل ملفي الشخصي",
                          icon: Icons.settings,
                          subtitle: "تعديل الحساب مثل الاسم والرقم ....الخ",

                          onTap: _showEditProfile,
                        ),
                        _buildProfileCard(
                          title: "الاعدادات",
                          icon: Icons.settings,
                          subtitle: "سياسة الخصوصية - الشروط والاحكام",
                          onTap: _showSettings,
                        ),
                        _buildProfileCard(
                          title: "مطور التطبيق",
                          icon: Icons.group,
                          subtitle: "تعرف على مطور التطبيق",
                          onTap: _showDevelopmentTeam,
                        ),
                        _buildProfileCard(
                          title: "عن التطبيق",
                          icon: Icons.info,
                          subtitle: "تعرف على تطبيق خيراتي ومميزاته",
                          onTap: _showAboutApp,
                        ),
                        _buildProfileCard(
                          title: "مشاركة التطبيق",
                          icon: Icons.share,
                          subtitle: "شارك التطبيق مع أصدقائك وعائلتك",
                          onTap: _shareApp,
                        ),
                        _buildProfileCard(
                          title: "الشكاوى والاقتراحات",
                          icon: Icons.feedback,
                          subtitle: "شاركنا رأيك أو ابلغنا عن مشكلة",
                          onTap: _showFeedbackForm,
                        ),
                        _buildProfileCard(
                          title: "حذف الحساب",
                          icon: Icons.delete,
                          subtitle: "حذف الحساب بشكل دائم",
                          titleColor: TColors.error,
                          leftIconColor: TColors.error,
                          rightIconColor: TColors.error,
                          subtitleColor: TColors.error.withOpacity(0.5),
                          onTap: _showDeleteAccountConfirmation,
                        ),
                        _buildProfileCard(
                          title: "تسجيل الخروج",
                          icon: Icons.logout,
                          subtitle: "تسجيل الخروج من التطبيق",
                          titleColor: Colors.redAccent,
                          leftIconColor: Colors.redAccent,
                          rightIconColor: Colors.redAccent,
                          subtitleColor: Colors.redAccent.withOpacity(0.4),
                          onTap: _showLogoutConfirmation,
                        ),
                        SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
      ),
    );
  }
}
