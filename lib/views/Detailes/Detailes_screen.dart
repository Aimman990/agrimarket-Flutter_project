import 'dart:async';
import 'package:agrimarket/controller/FavoriteProduct.dart';
import 'package:agrimarket/controller/order_controller.dart';
import 'package:agrimarket/models/order.dart';
import 'package:agrimarket/views/Detailes/widget/button_det.dart';
import 'package:agrimarket/views/cart/cart_screen.dart';
import 'package:agrimarket/views/cart/widget/cart_provider.dart';
import 'package:agrimarket/views/cart/widget/shared_preferences_helper.dart';
import 'package:agrimarket/views/favorite/favorite_provider.dart';
import 'package:agrimarket/views/widgets/custom_widget/cbutton.dart';
import 'package:flutter/material.dart';
import 'package:agrimarket/views/constants/colors.dart';
import 'package:agrimarket/views/constants/sizes.dart';
import 'package:agrimarket/views/widgets/custom_widget/ctext.dart';
import 'package:agrimarket/views/widgets/custom_widget/image_dialog.dart';
import 'package:agrimarket/controller/farmer_controller.dart';
import 'package:agrimarket/models/farmer.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:agrimarket/models/product.dart';
import 'package:vibration/vibration.dart';
import '../constants/shadow.dart';
import '../widgets/custom_widget/cimages.dart';
import '../widgets/custom_widget/cmsg.dart';

class ProductDetailPage extends StatefulWidget {
  final Product product;
  ProductDetailPage({required this.product});

  @override
  _ProductDetailPageState createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  bool _isAddedToCart = false; // أضف هذا المتغير كمتغير حالة في أعلى الكلاس
  bool _isLoadingCartCheck = true;

  int quantity = 1;
  late Future<Farmer> futureFarmer;
  final FarmerController farmerController = FarmerController();
  final OrderController orderController = OrderController();

  late PageController _pageController;
  int _currentPage = 0;
  Timer? _timer;
  final TextEditingController _quantityController = TextEditingController();
  bool _isSafetyInstructionsExpanded = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final farmerId = widget.product.farmerId;
    futureFarmer = farmerController.fetchFarmerById(farmerId);
    _pageController = PageController(initialPage: _currentPage);
    _startAutoScroll();
    _quantityController.text = quantity.toString();
    _checkProductInCart();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _timer?.cancel();
    _quantityController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _checkProductInCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final customerId = prefs.getInt('user_id');
      if (customerId == null) {
        setState(() => _isLoadingCartCheck = false);
        return;
      }

      final cartItems = await SharedPreferencesHelper.getCartItems();
      final exists = cartItems.any(
        (item) =>
            item['productId'] == widget.product.productId &&
            item['customerId'] == customerId,
      );

      setState(() {
        _isAddedToCart = exists;
        _isLoadingCartCheck = false;
      });
    } catch (e) {
      setState(() => _isLoadingCartCheck = false);
      print('Error checking cart: $e');
    }
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(Duration(seconds: 3), (timer) {
      if (_currentPage < widget.product.productImages!.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }
      _pageController.animateToPage(
        _currentPage,
        duration: Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  void increase() {
    setState(() {
      if (quantity + 1 > widget.product.quantity) {
        CustomMessage.show(context, message: "الكمية المطلوبة غير متوفرة");
      } else if (quantity + 1 > 1500) {
        CustomMessage.show(context, message: "الحد الأقصى للزيادة هو 1500");
      } else {
        quantity++;
        _quantityController.text = quantity.toString();
      }
    });
  }

  void decrease() {
    if (quantity > 1) {
      setState(() {
        quantity--;
        _quantityController.text = quantity.toString();
      });
    }
  }

  void confirmQuantity(String value) {
    final newQuantity = int.tryParse(value);
    if (newQuantity != null) {
      if (newQuantity > widget.product.quantity) {
        CustomMessage.show(context, message: "الكمية المطلوبة غير كافية");
        setState(() {
          quantity = widget.product.quantity;
          _quantityController.text = quantity.toString();
        });
      } else if (newQuantity > 1500) {
        CustomMessage.show(context, message: "الحد الأقصى للزيادة هو 1500");
        setState(() {
          quantity = 1500;
          _quantityController.text = quantity.toString();
        });
      } else if (newQuantity >= 1) {
        setState(() {
          quantity = newQuantity;
        });
      } else {
        CustomMessage.show(context, message: "الكمية يجب أن تكون على الأقل 1");
        setState(() {
          quantity = 1;
          _quantityController.text = quantity.toString();
        });
      }
    } else {
      CustomMessage.show(context, message: "الرجاء إدخال رقم صحيح");
      setState(() {
        _quantityController.text = quantity.toString();
      });
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}-${date.month}-${date.year}';
  }

  void _toggleFavorite(FavoriteProvider favoriteProvider) async {
    if (favoriteProvider.favoriteProducts.any(
      (p) => p.productId == widget.product.productId,
    )) {
      await favoriteProvider.removeFavorite(widget.product.productId);
      CustomMessage.show(context, message: "تمت الإزالة من المفضلة");
    } else {
      await favoriteProvider.addFavorite(widget.product);
      CustomMessage.show(context, message: "تمت الإضافة إلى المفضلة");
    }
  }

  @override
  Widget build(BuildContext context) {
    final favoriteProvider = Provider.of<FavoriteProvider>(context);
    double total = quantity * widget.product.price;

    if (widget.product.productImages == null ||
        widget.product.productImages!.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: TColors.primary,
          centerTitle: true,
          title: Text(widget.product.productName),
        ),
        body: Center(child: Text('لا توجد صور متاحة لهذا المنتج')),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: TColors.primary,
          centerTitle: true,
          title: Text(
            widget.product.productName,
            style: TextStyle(
              fontSize: TSizes.fontSizeXl,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          iconTheme: IconThemeData(color: Colors.white),
        ),
        body: SingleChildScrollView(
          controller: _scrollController,
          child: Column(
            children: [
              // عرض الصور
              Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  SizedBox(
                    height: 300,
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: widget.product.productImages!.length,
                      onPageChanged: (index) {
                        setState(() {
                          _currentPage = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return ImageDialog(
                                  image: widget.product.productImages![index],
                                );
                              },
                            );
                          },
                          child: CustomImages(
                            imagesPath: widget.product.productImages![index],
                            height: 300,
                            width: double.infinity,
                            fit: BoxFit.fill,
                            borderRadius: BorderRadius.all(Radius.zero),
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    bottom: 10,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        widget.product.productImages!.length,
                        (index) => Container(
                          margin: EdgeInsets.symmetric(horizontal: 4),
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color:
                                _currentPage == index
                                    ? TColors.primary
                                    : Colors.grey.withOpacity(0.5),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 16,
                    left: 16,
                    child: GestureDetector(
                      onTap: () => _toggleFavorite(favoriteProvider),
                      child: Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 5,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          favoriteProvider.favoriteProducts.any(
                                (p) => p.productId == widget.product.productId,
                              )
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: Colors.red,
                          size: TSizes.iconLg,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              // تفاصيل المنتج
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // اسم المنتج
                    Text(
                      widget.product.productName,
                      style: TextStyle(
                        fontSize: TSizes.fontSizeXl,
                        fontWeight: FontWeight.bold,
                        color: TColors.primary,
                      ),
                    ),
                    SizedBox(height: 10),
                    // وصف المنتج
                    Text(
                      widget.product.description ?? 'لا يوجد وصف',
                      style: TextStyle(
                        fontSize: TSizes.fontSizeMd,
                        color: Colors.black54,
                      ),
                    ),
                    SizedBox(height: 20),
                    // السعر والكمية
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'السعر: ${widget.product.price} ري',
                          style: TextStyle(
                            fontSize: TSizes.fontSizeLg,
                            fontWeight: FontWeight.bold,
                            color: TColors.primary,
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              height: 40,
                              width: 40,
                              decoration: BoxDecoration(
                                color: TColors.primary,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: IconButton(
                                icon: Icon(
                                  Icons.add,
                                  color: TColors.white,
                                  size: 22,
                                ),
                                onPressed: () {
                                  Vibration.vibrate(duration: 30);
                                  increase();
                                },
                              ),
                            ),
                            SizedBox(width: 10),
                            Container(
                              width: 50,
                              child: TextField(
                                textAlign: TextAlign.center,
                                controller: _quantityController,
                                keyboardType: TextInputType.number,
                                onSubmitted: confirmQuantity,

                                onTapOutside: (event) {
                                  // إلغاء التركيز عند الضغط خارج الحقل
                                  FocusScope.of(context).unfocus();
                                },
                                decoration: InputDecoration(
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(
                                      color: TColors.primary,
                                      width: 1,
                                    ), // حدود خضراء عند التركيز
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 10),
                            Container(
                              height: 40,
                              width: 40,
                              decoration: BoxDecoration(
                                color: TColors.primary.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: IconButton(
                                icon: Icon(
                                  Icons.remove,
                                  color: TColors.black,
                                  size: 22,
                                ),
                                onPressed: () {
                                  Vibration.vibrate(duration: 30);
                                  decrease();
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    // الكمية وتاريخ النشر
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'الكمية المتاحة: ${widget.product.quantity}',
                          style: TextStyle(
                            fontSize: TSizes.fontSizeMd,
                            color: Colors.black54,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'تاريخ النشر: ${_formatDate(widget.product.createdAt)}',
                          style: TextStyle(
                            fontSize: TSizes.fontSizeMd,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    // معلومات المزارع
                    FutureBuilder<Farmer>(
                      future: futureFarmer,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                TColors.primary,
                              ),
                            ),
                          );
                        } else if (snapshot.hasError) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.error, color: Colors.red, size: 40),
                                SizedBox(height: 10),
                                Text(
                                  'عفواً، فشل جلب بيانات المزارع. تحقق من اتصال الإنترنت.',
                                  style: TextStyle(
                                    fontSize: TSizes.fontSizeMd,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          );
                        } else if (!snapshot.hasData || snapshot.data == null) {
                          return Center(child: Text('لا توجد بيانات للمزارع.'));
                        } else {
                          final farmer = snapshot.data!;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'معلومات المزارع',
                                style: TextStyle(
                                  fontSize: TSizes.fontSizeLg,
                                  fontWeight: FontWeight.bold,
                                  color: TColors.primary,
                                ),
                              ),
                              SizedBox(height: 10),
                              ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: TColors.primary.withOpacity(
                                    0.2,
                                  ),
                                  child: Icon(
                                    Icons.person,
                                    color: TColors.primary,
                                  ),
                                ),
                                title: Text(
                                  farmer.farmerName,
                                  style: TextStyle(
                                    fontSize: TSizes.fontSizeMd,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  'رقم الهاتف: ${farmer.farmerPhone}\nالبريد الإلكتروني: ${farmer.email}\nاسم المزرعة: ${farmer.farmName}\nالموقع: ${farmer.location}',
                                  style: TextStyle(
                                    fontSize: TSizes.fontSizeSm,
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                              SizedBox(height: 20),
                              Row(
                                children: [
                                  // الزر الأول: "اتصال"
                                  Expanded(
                                    child: CustomButtonDetailes(
                                      text: "اتصال",
                                      icon: Icons.phone,
                                      bakcolor: Colors.green[300]!,
                                      textColor: TColors.secondry,
                                      iconColor: TColors.secondry,
                                      textSize: TSizes.fontSizeMd,
                                      height: 55,
                                      onPressed: () {
                                        _launchPhoneApp(farmer.farmerPhone);
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 8), // مسافة بين الزرين
                                  // الزر الثاني: "تفاصيل الدفع"
                                  Expanded(
                                    child: CustomButtonDetailes(
                                      text: "تفاصيل الدفع",
                                      icon: Icons.payment,
                                      bakcolor: Colors.orange[300]!,
                                      textColor: TColors.secondry,
                                      iconColor: TColors.secondry,
                                      textSize: TSizes.fontSizeMd,
                                      height: 55,
                                      onPressed: () {
                                        _showFarmerDetailsDialog(
                                          context,
                                          farmer,
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        }
                      },
                    ),
                    SizedBox(height: 20),
                    // إرشادات السلامة
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _isSafetyInstructionsExpanded =
                              !_isSafetyInstructionsExpanded;
                        });
                        if (_isSafetyInstructionsExpanded) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            _scrollController.animateTo(
                              _scrollController.position.maxScrollExtent,
                              duration: Duration(milliseconds: 500),
                              curve: Curves.easeInOut,
                            );
                          });
                        }
                      },
                      child: AnimatedContainer(
                        duration: Duration(milliseconds: 300),
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color:
                              _isSafetyInstructionsExpanded
                                  ? TColors.primary.withOpacity(0.1)
                                  : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: TColors.primary.withOpacity(0.2),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "إرشادات السلامة",
                                  style: TextStyle(
                                    fontSize: TSizes.fontSizeLg,
                                    fontWeight: FontWeight.bold,
                                    color: TColors.primary,
                                  ),
                                ),
                                Icon(
                                  _isSafetyInstructionsExpanded
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  color: TColors.primary,
                                ),
                              ],
                            ),
                            if (_isSafetyInstructionsExpanded)
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "1. تأكد من صحة المنتج قبل الشراء.\n2. تواصل مع المزارع في حال وجود أي استفسارات حول المنتج.\n3. تواصل مع فريق الدعم في حال واجهت اي مشاكل بالتطبيق.",
                                      style: TextStyle(
                                        fontSize: TSizes.fontSizeSm,
                                        color: Colors.black54,
                                      ),
                                    ),
                                    SizedBox(height: 10),
                                    Text(
                                      "مهم :",
                                      style: TextStyle(
                                        fontSize: TSizes.fontSizeMd,
                                        color: TColors.primary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 10),
                                    Text(
                                      "1. المنتجات هذه من مزارعين فعليين، حيث تم التأكد من معلومات المزارع وبياناته قبل دخوله التطبيق.\n2.   كن حريصاً عند الطلب أن تطبع طلبك كملف PDF واحتفظ به حتى التسليم  هذه الخطوة تضمن وجود إثبات بينك وبين المزارع سواء كان الدفع عن طريق حوالة أو بعد الاستلام، وذلك لضمان موثوقية التطبيق. شكراً لتفهمك .\n3. نسعي دائما في خدمتكم .",
                                      style: TextStyle(
                                        fontSize: TSizes.fontSizeSm,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // الجزء السفلي (إضافة للسلة والمجموع)
        bottomNavigationBar: IntrinsicHeight(
          child: Container(
            // height: 90,
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: Offset(0, -4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  // الزر (يأخذ المساحة المتاحة)
                  Expanded(
                    child:
                        _isLoadingCartCheck
                            ? const Center(child: CircularProgressIndicator())
                            : widget.product.quantity <= 0
                            ? CustomButtonDetailes(
                              text: "المخزون انتهى",
                              icon: Icons.inventory_outlined,
                              bakcolor: Colors.grey, // لون الخلفية رمادي
                              textColor: Colors.black54,
                              textSize: TSizes.fontSizeX,
                              height: 60,
                              enabled: false, // تعطيل الزر
                              onPressed: () {},
                            )
                            : _isAddedToCart
                            ? GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CartPage(),
                                  ),
                                );
                              },
                              child: Container(
                                height: 60,
                                decoration: BoxDecoration(
                                  color: TColors.primary,
                                  borderRadius: BorderRadius.circular(32),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    // دائرة بعدد العناصر
                                    Consumer<CartProvider>(
                                      builder: (context, cartProvider, child) {
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            right: 16,
                                          ),
                                          child: Container(
                                            width: 30, // عرض ثابت للدائرة
                                            height: 30, // ارتفاع ثابت للدائرة
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle,
                                            ),
                                            alignment: Alignment.center,
                                            child: Text(
                                              "${cartProvider.itemCount}", // عرض عدد العناصر في السلة
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.black,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                    CustomText(
                                      title: "استعراض السلة",
                                      size: TSizes.fontSizeLg,
                                      weight: FontWeight.bold,
                                      color: TColors.white,
                                    ),
                                    // السعر
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                      child: Text(
                                        '${total.toString()} ريال',
                                        style: TextStyle(
                                          fontSize: TSizes.fontSizeLg,
                                          fontWeight: FontWeight.bold,
                                          color: TColors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            : CustomButtonDetailes(
                              text: "إضافة للسلة",
                              icon: Icons.shopping_cart,
                              bakcolor: TColors.primary,
                              textColor: TColors.white,
                              textSize: TSizes.fontSizeX,
                              height: 60,
                              enabled: true, // الزر مفعل لأن الكمية متاحة
                              onPressed: () => _addToCart(),
                            ),
                  ),
                  // ملء المساحة الفارغة بين الزر والنص
                  // Spacer(),
                  // SizedBox(width: 10),
                  // النصوص ("المجموع" و"السعر") تظهر فقط إذا لم يكن الزر "استعراض السلة"
                  if (!_isAddedToCart)
                    Padding(
                      padding: const EdgeInsets.only(right: 10.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "المجموع",
                            style: TextStyle(
                              fontSize: TSizes.fontSizeLg,
                              color: TColors.secondry,
                            ),
                          ),

                          Text(
                            '${total.toString()} ريال',
                            style: TextStyle(
                              fontSize: TSizes.fontSizeX,
                              fontWeight: FontWeight.bold,
                              color: TColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _addToCart() async {
    try {
      // الحصول على بيانات المستخدم من SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final customerId = prefs.getInt('user_id');
      if (customerId == null) {
        CustomMessage.show(context, message: "يجب تسجيل الدخول أولاً");
        return;
      }

      // التحقق من المزارع الحالي والسلة
      final cartProvider = Provider.of<CartProvider>(context, listen: false);
      if (cartProvider.cartItems.isNotEmpty) {
        // التحقق مما إذا كانت السلة تحتوي على منتجات لمزارع مختلف
        final firstFarmerId = cartProvider.cartItems.first['farmerId'];
        if (firstFarmerId != widget.product.farmerId) {
          // عرض BottomSheet لتحذير المستخدم
          await showModalBottomSheet(
            context: context,
            isScrollControlled: true, // يتيح التحكم في ارتفاع الـ BottomSheet
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(32), // انحناء الزوايا العلوية
              ),
            ),
            builder: (BuildContext context) {
              return Directionality(
                textDirection: TextDirection.rtl,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // مؤشر أعلى الـ BottomSheet
                      Container(
                        width: 60,
                        height: 5,
                        decoration: BoxDecoration(
                          color: TColors.primary,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        margin: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      const SizedBox(height: 16),

                      // أيقونة التحذير مع خلفية دائرية
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: TColors.error.withOpacity(0.1),
                          shape: BoxShape.circle, // خلفية دائرية
                        ),
                        child: Icon(
                          Icons.warning_amber_rounded,
                          color: TColors.error,
                          size: 48,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "إفراع السلة!!",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: TColors.error,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "يجب إفراغ السلة من المنتجات المضافة سابقاً لكي يتم إجراء طلب جديد لمزارع آخر.",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.black54),
                      ),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          CustomButton(
                            title: "موافق",
                            onPressed: () {
                              Vibration.vibrate(
                                duration: 30,
                              ); // تفعيل الاهتزاز لمدة 30 ميلي ثاني
                              // حذف محتويات السلة وإضافة المنتج الجديد
                              cartProvider.clearCart();
                              Navigator.pop(context); // إغلاق BottomSheet
                              _addProductToCart(cartProvider, customerId);
                            },
                            width: 150,
                            color: TColors.error.withOpacity(0.9),
                          ),

                          CustomButton(
                            title: "إلغاء",
                            onPressed: () {
                              Vibration.vibrate(
                                duration: 30,
                              ); // تفعيل الاهتزاز لمدة 30 ميلي ثاني
                              Navigator.pop(context); // إغلاق BottomSheet
                            },
                            width: 150,
                            color: TColors.softGrey,
                            textColor: TColors.black,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              );
            },
          );
          return; // التوقف هنا إذا تم عرض BottomSheet
        }
      }

      // إذا كانت السلة فارغة أو تحتوي على منتجات لنفس المزارع، نضيف المنتج مباشرة
      _addProductToCart(cartProvider, customerId);
    } catch (e) {
      CustomMessage.show(context, message: "فشل الإضافة: ${e.toString()}");
    }
  }

  void _addProductToCart(CartProvider cartProvider, int customerId) {
    // إنشاء طلب جديد مع تفاصيل المنتج والكمية المتاحة
    final newOrder = {
      'orderId': 0,
      'customerId': customerId,
      'farmerId': widget.product.farmerId,
      'productId': widget.product.productId,
      'orderDate': DateTime.now().toString(),
      'quantity': quantity,
      'price': widget.product.price ?? 0, // تأكد من وجود السعر
      'totalAmount':
          (widget.product.price ?? 0) * quantity, // تأكد من حساب الإجمالي
      'paymentMethod': 'عند الاستلام',
      'status': 'في السلة',
      'productName': widget.product.productName,
      'productImages': widget.product.productImages,
      'availableQuantity':
          widget.product.quantity, // تأكد من وجود الكمية المتاحة
    };

    // إضافة المنتج إلى CartProvider
    cartProvider.addToCart(newOrder);

    setState(() => _isAddedToCart = true);
    CustomMessage.show(context, message: "تمت الإضافة للسلة");
  }

  void _launchPhoneApp(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      CustomMessage.show(context, message: 'لا يمكن فتح تطبيق الاتصال');
    }
  }

  void _showFarmerDetailsDialog(BuildContext context, Farmer farmer) {
    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(32),
            ),
            contentPadding: EdgeInsets.zero, // Remove default padding
            titlePadding: EdgeInsets.zero, // Remove default title padding
            title: Column(
              children: [
                // Header as part of the dialog structure
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: TColors.primary,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      'تفاصيل الدفع',
                      style: TextStyle(
                        fontSize: TSizes.fontSizeLg,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            content: Container(
              padding: EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: SelectableText(
                      farmer.paymentDetails?.isNotEmpty == true
                          ? '${farmer.paymentDetails}'
                          : 'تواصل مع المزارع للحصول على تفاصيل الدفع : ${farmer.farmerPhone}',
                      style: TextStyle(
                        fontSize: TSizes.fontSizeMd,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'إغلاق',
                    style: TextStyle(color: TColors.primary),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
