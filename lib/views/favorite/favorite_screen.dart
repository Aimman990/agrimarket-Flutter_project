import 'package:agrimarket/models/product.dart';
import 'package:agrimarket/views/Detailes/Detailes_screen.dart';
import 'package:agrimarket/views/widgets/custom_widget/cicons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:agrimarket/views/constants/colors.dart';
import 'package:agrimarket/views/constants/sizes.dart';
import 'package:agrimarket/views/favorite/favorite_provider.dart';
import 'package:agrimarket/views/widgets/custom_widget/calertdialog.dart';
import 'package:agrimarket/views/widgets/custom_widget/cmsg.dart';

class FavoritesPage extends StatefulWidget {
  @override
  _FavoritesPageState createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  bool isLoading = true; // حالة التحميل
  bool isOffline = false; // حالة عدم الاتصال

  @override
  void initState() {
    super.initState();
    checkConnectivity(); // التحقق من الاتصال عند بدء الصفحة
    loadFavorites(); // تحميل المفضلة
  }

  Future<void> checkConnectivity() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      setState(() {
        isOffline = true;
      });
    } else {
      setState(() {
        isOffline = false;
      });
    }
  }

  Future<void> loadFavorites() async {
    final favoriteProvider = Provider.of<FavoriteProvider>(
      context,
      listen: false,
    );
    try {
      await favoriteProvider.loadFavorites();
      setState(() {
        isLoading = false; // إيقاف حالة التحميل بعد انتهاء جلب البيانات
      });
    } catch (e) {
      print('Error loading favorites: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final favoriteProvider = Provider.of<FavoriteProvider>(context);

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
              "المفضلة",
              style: TextStyle(fontSize: TSizes.fontSizeXl),
            ),
            leading: Padding(
              padding: const EdgeInsets.all(4.0),

              child:
                  !favoriteProvider.favoriteProducts.isEmpty
                      ? IconButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) {
                              return CustomAlertDialog(
                                title: "تحذير !!",
                                content: "هل أنت متأكد من حذف المفضلة ككل؟",
                                firstButtonText: "حذف",
                                secondButtonText: "إلغاء",
                                onFirstButtonPressed: () {
                                  favoriteProvider.clearFavorites();
                                  CustomMessage.show(
                                    context,
                                    message: "تم حذف المفضلة بنجاح",
                                  );
                                },
                                onSecondButtonPressed: () {},
                                backgroundColor: Colors.white,
                                width: 300,
                                height: 150,
                                borderColor: TColors.error,
                                firstButtonBackgroundColor: TColors.error,
                                icon: Icons.delete_forever,
                                iconColor: TColors.error,
                              );
                            },
                          );
                        },
                        icon: Icon(
                          Icons.delete_forever,
                          color: Colors.white,
                          size: TSizes.iconLg + 4,
                        ),
                      )
                      : SizedBox.shrink(), // إذا كانت القائمة فارغة، لا يتم عرض أي شيء
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
        ),
      ),
      body:
          isLoading
              ? Center(
                child: CircularProgressIndicator(),
              ) // عرض مؤشر دائري أثناء التحميل
              : isOffline || !favoriteProvider.areProductsAvailable()
              ? Center(
                child: Text(
                  'لا يمكن عرض المفضلة بسبب فقدان الاتصال.',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
              )
              : favoriteProvider.favoriteProducts.isEmpty
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    CustomIcon(
                      icon: Icons.do_not_disturb_outlined,
                      size: 200,
                      color: Colors.grey[200],
                    ),

                    Text(
                      'لا توجد منتجات مفضلة بعد.',
                      style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                    ),
                  ],
                ),
              )
              : ListView.builder(
                itemCount: favoriteProvider.favoriteProducts.length,
                itemBuilder: (context, index) {
                  final product = favoriteProvider.favoriteProducts[index];
                  return buildProductCard(product); // استخدام دالة بناء البطاقة
                },
              ),
    );
  }

  /// دالة بناء البطاقة للمنتجات المفضلة
  Widget buildProductCard(Product product) {
    return Padding(
      padding: const EdgeInsets.only(right: 16, left: 16, top: 8, bottom: 8),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductDetailPage(product: product),
            ),
          );
        },
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Card(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(32),
            ),
            margin: EdgeInsets.zero, // إزالة الهامش بين البطاقات
            child: Row(
              children: [
                // الصورة أو أيقونة الفشل
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child:
                      product.productImages.isEmpty
                          ? Container(
                            width: 80,
                            height: 80,
                            color: Colors.grey[200],
                            child: Icon(
                              Icons.error_outline,
                              color: Colors.red,
                              size: 40,
                            ),
                          )
                          : Image.network(
                            product.productImages.first,
                            width: 80,
                            height: 80,
                            fit: BoxFit.fill,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 80,
                                height: 80,
                                color: Colors.grey[200],
                                child: Icon(
                                  Icons.error_outline,
                                  color: Colors.red,
                                  size: 40,
                                ),
                              );
                            },
                          ),
                ),
                SizedBox(width: 10),
                // التفاصيل
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.productName,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: TColors.primary,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'السعر: ${product.price} ري',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // أيقونة الحذف
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red, size: 28),
                  onPressed: () {
                    final favoriteProvider = Provider.of<FavoriteProvider>(
                      context,
                      listen: false,
                    );
                    favoriteProvider.removeFavorite(product.productId);
                    CustomMessage.show(
                      context,
                      message: "تم حذف المنتج من المفضلة بنجاح",
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
