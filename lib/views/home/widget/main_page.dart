import 'package:agrimarket/views/categories/widget/category_tabbar.dart';
import 'package:agrimarket/views/favorite/favorite_provider.dart';
import 'package:agrimarket/views/home/advertisements/advert_provider.dart';
import 'package:agrimarket/views/home/widget/search/search_filter.dart';
import 'package:agrimarket/views/widgets/custom_widget/cicons.dart';
import 'package:agrimarket/views/widgets/custom_widget/ctext.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:agrimarket/views/constants/colors.dart';
import 'package:agrimarket/views/constants/sizes.dart';
import 'package:agrimarket/views/home/widget/notfication_but.dart';
import 'package:agrimarket/views/home/widget/search/search_bar.dart';
import 'package:agrimarket/views/home/advertisements/slider.dart';
import 'package:agrimarket/views/Detailes/Detailes_screen.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import '../../../controller/categories_controller.dart';
import '../../../controller/product_controller.dart';
import '../../../models/Category.dart';
import '../../../models/product.dart';
import '../../categories/contents_Tab.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class MainPage extends StatefulWidget {
  @override
  _MainPageState createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int selectedTabIndex = 0;
  List<Category> categories = [];
  List<Product> allProducts = [];
  List<Product> filteredProducts = [];
  final CategoryController categoryController = CategoryController();
  final RefreshController _refreshController = RefreshController(
    initialRefresh: false,
  );
  bool isSearchBarVisible = false;
  String currentSearchQuery = '';
  final ScrollController _scrollController = ScrollController();
  bool hasError = false; // متغير جديد لتخزين حالة الخطأ

  @override
  void initState() {
    super.initState();
    fetchCategories();
    fetchProducts();
    // تأجيل تنفيذ الكود حتى انتهاء بناء الواجهة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final advertisementProvider = Provider.of<AdvertisementProvider>(
        context,
        listen: false,
      );
      advertisementProvider.fetchAdvertisements();
    });

    // عرض التلميح عند دخول المستخدم للصفحة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showRefreshHint(context);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> checkConnectivity() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      print('No internet connection');
    } else {
      print('Internet connection available');
    }
  }

  Future<void> fetchCategories() async {
    try {
      final fetchedCategories = await categoryController.fetchCategories();
      setState(() {
        categories = fetchedCategories;
        hasError = false; // إزالة حالة الخطأ عند نجاح التحميل
      });
    } catch (e) {
      print('Error fetching categories: $e');
      setState(() {
        hasError = true; // تحديث حالة الخطأ عند الفشل
      });
    }
  }

  Future<void> fetchProducts() async {
    try {
      final products = await ProductController().fetchProducts();
      setState(() {
        allProducts = products;
        filteredProducts = products;
        hasError = false; // إزالة حالة الخطأ عند نجاح التحميل
      });
    } catch (e) {
      print('Error fetching products: $e');
      setState(() {
        hasError = true; // تحديث حالة الخطأ عند الفشل
      });
    }
  }

  void navigateToProductDetail(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailPage(product: product),
      ),
    );
  }

  Future<void> _onRefresh() async {
    try {
      // إغلاق الرسالة إذا كانت مفتوحة
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      await fetchCategories();
      await fetchProducts();
      final advertisementProvider = Provider.of<AdvertisementProvider>(
        context,
        listen: false,
      );
      await advertisementProvider.fetchAdvertisements();
      // تحديث بيانات المفضلة باستخدام Provider
      final favoriteProvider = Provider.of<FavoriteProvider>(
        context,
        listen: false,
      );
      await favoriteProvider.loadFavorites();

      _refreshController.refreshCompleted();
    } catch (e) {
      _refreshController.refreshFailed();
      setState(() {
        hasError = true; // تحديث حالة الخطأ عند فشل التحديث
      });
    }
  }

  void _performSearch(String query) {
    setState(() {
      currentSearchQuery = query;
      filteredProducts =
          allProducts.where((product) {
            return product.productName.toLowerCase().contains(
              query.toLowerCase(),
            );
          }).toList();
    });
  }

  void _onFilterPressed() {
    FilterDialog.showFilterDialog(
      context,
      onApplyFilters: (
        String? sortBy,
        String? hashtag,
        double? minPrice,
        double? maxPrice,
        DateTime? selectedDate,
      ) {
        _applyFilters(sortBy, hashtag, minPrice, maxPrice, selectedDate);
      },
      allProducts: allProducts,
    );
  }

  void _applyFilters(
    String? sortBy,
    String? hashtag,
    double? minPrice,
    double? maxPrice,
    DateTime? selectedDate,
  ) {
    setState(() {
      filteredProducts =
          allProducts.where((product) {
            bool matchesPrice = true;
            bool matchesHashtag = true;
            bool matchesDate = true;

            if (minPrice != null && maxPrice != null) {
              matchesPrice =
                  product.price >= minPrice && product.price <= maxPrice;
            }
            if (hashtag != null && hashtag.isNotEmpty) {
              matchesHashtag = product.productName.contains(
                hashtag.replaceAll('#', ''),
              );
            }
            if (selectedDate != null) {
              matchesDate =
                  DateFormat('yyyy-MM-dd').format(product.createdAt) ==
                  DateFormat('yyyy-MM-dd').format(selectedDate);
            }
            return matchesPrice && matchesHashtag && matchesDate;
          }).toList();

      if (sortBy == 'price_asc') {
        filteredProducts.sort((a, b) => a.price.compareTo(b.price));
      } else if (sortBy == 'price_desc') {
        filteredProducts.sort((a, b) => b.price.compareTo(a.price));
      }
    });
  }

  Future<void> showRefreshHint(BuildContext context) async {
    // الحصول على مثيل SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    // await prefs.remove('hasShownRefreshHint');

    // التحقق مما إذا كانت الرسالة قد تم عرضها من قبل
    bool hasShownHint = prefs.getBool('hasShownRefreshHint') ?? false;

    if (!hasShownHint) {
      // عرض الرسالة
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Center(
            child: Text(
              'اسحب للأسفل لتحديث البيانات',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          backgroundColor: TColors.primary,
          duration: Duration(minutes: 2), // مدة عرض الرسالة
          behavior: SnackBarBehavior.floating, // جعل الـ Snackbar طافيًا
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32), // تصميم دائري للـ Snackbar
          ),
        ),
      );

      // تحديث الحالة في SharedPreferences
      await prefs.setBool('hasShownRefreshHint', true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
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
          child: AppBar(
            centerTitle: true,
            title: const Text(
              "خيراتي",
              style: TextStyle(fontSize: TSizes.fontSizeXl + 5),
            ),
            leading: Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(left: 16),
              // child: const MyNotificationButton(),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: IconButton(
                  icon: Icon(Icons.search, color: Colors.white, size: 32),
                  onPressed: () {
                    setState(() {
                      isSearchBarVisible = !isSearchBarVisible;
                    });

                    // التمرير إلى الأعلى عند الضغط على زر البحث
                    if (isSearchBarVisible || !isSearchBarVisible) {
                      _scrollController.animateTo(
                        0,
                        duration: Duration(milliseconds: 500),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                ),
              ),
            ],
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SmartRefresher(
          controller: _refreshController,
          enablePullDown: true,
          header: const ClassicHeader(
            refreshingText: 'جارٍ التحميل...',
            completeText: 'تم التحديث!',
            failedText: 'فشل التحديث!',
            idleText: 'اسحب لأسفل لتحديث',
            releaseText: 'أفلت لتحديث',
            textStyle: TextStyle(color: TColors.primary),
            refreshingIcon: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(TColors.primary),
            ),
          ),
          onRefresh: _onRefresh,
          child:
              hasError
                  ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomIcon(
                          icon: Icons.wifi_off_outlined,
                          size: 100,
                          color: TColors.secondry,
                        ),
                        CustomText(
                          title: 'حدث خطأ في الشبكة تحقق من الاتصال .',
                          size: 18,
                          color: Colors.red,
                        ),
                        SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              hasError = false; // إعادة تعيين حالة الخطأ
                            });
                            _onRefresh(); // إعادة المحاولة
                          },
                          style: ElevatedButton.styleFrom(
                            minimumSize: Size(20, 40),
                            backgroundColor: TColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(32),
                            ),
                          ),
                          child: CustomText(
                            title: 'إعادة المحاولة',
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  )
                  : CustomScrollView(
                    controller: _scrollController,
                    slivers: [
                      if (isSearchBarVisible)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(
                              top: 16,
                              left: 16,
                              right: 16,
                            ),
                            child: SearchBar1(
                              onSearch: (query) {
                                _performSearch(query);
                              },
                              allProducts:
                                  allProducts
                                      .map((product) => product.productName)
                                      .toList(),
                              onFilterPressed: _onFilterPressed,
                            ),
                          ),
                        ),
                      SliverPersistentHeader(
                        floating: true,
                        delegate: _SliverAppBarDelegate(
                          minHeight: 100.0,
                          maxHeight: 100.0,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 10,
                                    offset: const Offset(-6, 6),
                                  ),
                                ],
                                borderRadius: BorderRadius.circular(32),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 8,
                              ),
                              child:
                                  categories.isEmpty
                                      ? _buildCategoryShimmer(context)
                                      : TabBarWidget(
                                        tabTitles: [
                                          'الكل',
                                          ...categories
                                              .map(
                                                (category) =>
                                                    category.categoryName,
                                              )
                                              .toList(),
                                        ],
                                        selectedIndex: selectedTabIndex,
                                        onTabSelected: (index) {
                                          setState(() {
                                            selectedTabIndex = index;
                                            filteredProducts = getFilteredItems(
                                              allProducts,
                                            );
                                          });
                                        },
                                      ),
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(child: SliderPage()),
                      SliverToBoxAdapter(child: Divider()),
                      FutureBuilder<List<Product>>(
                        future: ProductController().fetchProducts(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return SliverGrid(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 20,
                                    crossAxisSpacing: 20,
                                    mainAxisExtent:
                                        MediaQuery.of(context).size.width < 400
                                            ? 280.0
                                            : 270.0,
                                  ),
                              delegate: SliverChildBuilderDelegate(
                                (_, index) => buildShimmerCard(context),
                                childCount: 6,
                              ),
                            );
                          } else if (snapshot.hasError ||
                              !snapshot.hasData ||
                              snapshot.data!.isEmpty) {
                            return ProductGridView(
                              products: [],
                              onProductTap: (product) {},
                            );
                          } else {
                            return ProductGridView(
                              products: filteredProducts,
                              onProductTap: navigateToProductDetail,
                            );
                          }
                        },
                      ),
                    ],
                  ),
        ),
      ),
    );
  }

  Widget _buildCategoryShimmer(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal, // جعل التمرير أفقيًا

      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Row(
          // mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(7, (index) {
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Container(
                width: MediaQuery.of(context).size.width * 0.2,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(32),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  List<Product> getFilteredItems(List<Product> allItems) {
    if (selectedTabIndex == 0) {
      return allItems;
    } else {
      final categoryId = categories[selectedTabIndex - 1].categoryId;
      return allItems.where((item) => item.categoryId == categoryId).toList();
    }
  }

  Widget buildShimmerCard(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardHeight = screenWidth < 400 ? 280.0 : 270.0;
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            color: Colors.grey[300],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 4,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  child: Container(
                    color: Colors.grey[300],
                    height: double.infinity,
                    width: double.infinity,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Container(
                        height: 16,
                        width: 100,
                        color: Colors.grey[300],
                      ),
                      Row(
                        children: [
                          Container(
                            height: 12,
                            width: 50,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(width: 5),
                          Container(
                            height: 12,
                            width: 80,
                            color: Colors.grey[300],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final double minHeight;
  final double maxHeight;
  final Widget child;

  _SliverAppBarDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => maxHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox.expand(child: child);
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}
