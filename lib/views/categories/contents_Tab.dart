import 'package:agrimarket/views/widgets/custom_widget/cmsg.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../controller/product_controller.dart';
import '../../models/product.dart';
import '../constants/colors.dart';
import '../constants/sizes.dart';
import '../widgets/custom_widget/cicons.dart';
import '../widgets/custom_widget/cimages.dart';
import '../widgets/custom_widget/ctext.dart';

class ProductGridView extends StatelessWidget {
  final List<Product> products;
  final Function(Product) onProductTap;

  const ProductGridView({
    Key? key,
    required this.products,
    required this.onProductTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(80.0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomIcon(
                  icon: Icons.warning_amber_rounded,
                  color: TColors.primary,
                  size: 74,
                ),
                CustomText(
                  title: 'سيتم توفير المنتجات قريبًا',
                  size: 22,
                  weight: FontWeight.bold,
                  color: TColors.primary,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0),
        sliver: SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 20,
            crossAxisSpacing: 20,
            mainAxisExtent:
                MediaQuery.of(context).size.width < 400 ? 280.0 : 270.0,
          ),
          delegate: SliverChildBuilderDelegate(
            (_, index) => GestureDetector(
              onTap: () {
                onProductTap(products[index]);
              },
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: TColors.primary),
                  ),
                  child: Stack(
                    children: [
                      // الصورة والتفاصيل
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // الصورة
                          Expanded(
                            flex: 4,
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(24),
                              ),
                              child: CustomImages(
                                imagesPath:
                                    products[index].productImages.isNotEmpty
                                        ? products[index].productImages[0]
                                        : 'assets/images/default_image.png',
                                height: double.infinity,
                                width: double.infinity,
                                fit: BoxFit.fill,
                                showGradient: true,
                              ),
                            ),
                          ),
                          // تفاصيل المنتج
                          Expanded(
                            flex: 3,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                right: 28,
                                top: 10,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomText(
                                    title: products[index].productName,
                                    size:
                                        MediaQuery.of(context).size.width *
                                        0.05,
                                    weight: FontWeight.bold,
                                    color: TColors.secondry,
                                  ),
                                  SizedBox(height: 4),
                                  Row(
                                    children: [
                                      CustomText(
                                        title:
                                            "السعر: " +
                                            '${products[index].price.toStringAsFixed(2) + " ري"}',
                                        size:
                                            MediaQuery.of(context).size.width *
                                                0.03 +
                                            2,
                                        weight: FontWeight.bold,
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  Row(
                                    children: [
                                      CustomText(
                                        title:
                                            "الكمية: " +
                                            '${products[index].quantity}' +
                                            ' سلة',
                                        size:
                                            MediaQuery.of(context).size.width *
                                                0.03 +
                                            2,
                                        weight: FontWeight.bold,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      // شريط "جديد"
                      if (products[index].isNew)
                        Positioned(
                          bottom: 50,
                          left: -50, // لتغطية جزء من الحافة اليسرى
                          child: Transform.rotate(
                            angle: -0.5, // زاوية الدوران
                            child: Container(
                              height: 26,
                              width: 100,
                              decoration: BoxDecoration(
                                color: TColors.primary,
                                borderRadius: BorderRadius.only(
                                  bottomRight: Radius.circular(24),
                                  topRight: Radius.circular(24),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: CustomText(
                                  title: 'جديد',
                                  size: 14,
                                  weight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      // شريط "انتهى" إذا كانت الكمية صفر
                      if (products[index].quantity == 0)
                        Positioned(
                          top: 0,
                          right: 0,
                          left: 0,
                          child: Container(
                            height: 40,
                            decoration: BoxDecoration(
                              color: TColors.error,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(30),
                                topRight: Radius.circular(30),
                              ),
                            ),
                            child: Center(
                              child: CustomText(
                                title: 'انتهى',
                                size: 14,
                                weight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            childCount: products.length,
          ),
        ),
      ),
    );
  }

  Widget buildShimmerCard(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardHeight = screenWidth < 400 ? 280.0 : 270.0;
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          color: TColors.primary,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // الصورة
            Expanded(
              flex: 4,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                child: Container(
                  color: Colors.grey[800],
                  height: double.infinity,
                  width: double.infinity,
                ),
              ),
            ),
            // تفاصيل المنتج
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Container(height: 16, width: 100, color: Colors.grey[800]),
                    Row(
                      children: [
                        Container(
                          height: 12,
                          width: 50,
                          color: Colors.grey[800],
                        ),
                        const SizedBox(width: 5),
                        Container(
                          height: 12,
                          width: 80,
                          color: Colors.grey[800],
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
    );
  }
}
