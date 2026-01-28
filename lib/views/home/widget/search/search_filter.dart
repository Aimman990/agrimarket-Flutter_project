import 'package:agrimarket/views/constants/colors.dart';
import 'package:agrimarket/views/widgets/custom_widget/cmsg.dart';
import 'package:agrimarket/views/widgets/custom_widget/ctext.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import '../../../../models/product.dart';

class FilterDialog {
  // دالة لحساب أعلى سعر في القائمة
  static double calculateMaxPrice(List<Product> products) {
    if (products.isEmpty) return 0; // إذا كانت القائمة فارغة
    return products
        .map((product) => product.price)
        .reduce((a, b) => a > b ? a : b);
  }

  static Future<void> showFilterDialog(
    BuildContext context, {
    required Function(
      String? sortBy,
      String? hashtag,
      double? minPrice,
      double? maxPrice,
      DateTime? selectedDate,
    )
    onApplyFilters,
    required List<Product> allProducts,
  }) async {
    String? selectedSortBy;
    String? hashtagQuery;
    double minPrice = 0;
    double maxPrice = calculateMaxPrice(allProducts); // استخدام الدالة
    DateTime? selectedDate; // لتخزين التاريخ المختار

    // قيم مؤقتة للـ RangeSlider
    double tempMinPrice = minPrice;
    double tempMaxPrice = maxPrice;

    await showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            backgroundColor: Colors.white,
            contentPadding: EdgeInsets.zero,
            insetPadding: EdgeInsets.symmetric(horizontal: 16),
            content: StatefulBuilder(
              builder: (context, setState) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: MediaQuery.of(context).size.width * 0.9,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // العنوان
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            color: TColors.primary,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(24),
                              topRight: Radius.circular(24),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'فلترة المنتجات',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),

                        // باقي الحقول
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            // crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // قسم الترتيب
                              Directionality(
                                textDirection: TextDirection.rtl,
                                child: Card(
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(32),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        CustomText(
                                          title: 'ترتيب حسب:',

                                          weight: FontWeight.bold,
                                          size: 16,
                                        ),
                                        SizedBox(height: 8),
                                        DropdownButtonFormField<String>(
                                          decoration: InputDecoration(
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(32),
                                              borderSide: BorderSide(
                                                color:
                                                    TColors.primary, // لون أخضر
                                              ),
                                            ),
                                            contentPadding:
                                                EdgeInsets.symmetric(
                                                  horizontal: 16,
                                                ),
                                          ),
                                          value: selectedSortBy,
                                          items: [
                                            DropdownMenuItem(
                                              value: 'price_asc',
                                              alignment: Alignment(1, 0),
                                              child: CustomText(
                                                title:
                                                    'من الأقل سعرًا إلى الأعلى',
                                              ),
                                            ),
                                            DropdownMenuItem(
                                              value: 'price_desc',
                                              alignment: Alignment(1, 0),
                                              child: CustomText(
                                                title:
                                                    'من الأعلى سعرًا إلى الأقل',
                                              ),
                                            ),
                                          ],
                                          onChanged: (value) {
                                            setState(() {
                                              selectedSortBy = value;
                                            });
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 16),

                              // قسم الهاشتاق
                              Card(
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(32),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'ابحث باستخدام الهاشتاق (#):',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      TextField(
                                        decoration: InputDecoration(
                                          hintText: '#تفاح',
                                          prefixIcon: Icon(Icons.tag),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              32,
                                            ),
                                            borderSide: BorderSide(
                                              color:
                                                  TColors.primary, // لون أخضر
                                            ),
                                          ),
                                          contentPadding: EdgeInsets.symmetric(
                                            horizontal: 16,
                                          ),
                                        ),
                                        onChanged: (value) {
                                          setState(() {
                                            hashtagQuery = value.trim();
                                          });
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 16),

                              // قسم النطاق السعري
                              Card(
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(32),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'حدد النطاق السعري:',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      RangeSlider(
                                        values: RangeValues(
                                          tempMinPrice,
                                          tempMaxPrice,
                                        ),
                                        min: 0,
                                        max: maxPrice, // أعلى سعر في القائمة
                                        divisions: 1000,
                                        activeColor: TColors.primary,
                                        inactiveColor: Colors.green[100],
                                        labels: RangeLabels(
                                          '${tempMinPrice.toInt()} ر.ي',
                                          '${tempMaxPrice.toInt()} ر.ي',
                                        ),
                                        onChanged: (values) {
                                          setState(() {
                                            tempMinPrice = values.start;
                                            tempMaxPrice = values.end;
                                          });
                                        },
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('${tempMinPrice.toInt()} ر.ي'),
                                          Text('${tempMaxPrice.toInt()} ر.ي'),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 16),

                              // قسم التاريخ
                              Card(
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(32),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'اختر تاريخ إضافة المنتج:',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      TextField(
                                        readOnly: true,
                                        decoration: InputDecoration(
                                          hintText: 'اختر التاريخ',
                                          hintStyle: TextStyle(
                                            color: TColors.primary,
                                          ),
                                          prefixIcon: Icon(
                                            Icons.calendar_today,
                                            color: TColors.primary,
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              32,
                                            ),
                                            borderSide: BorderSide(
                                              color:
                                                  TColors.primary, // لون أخضر
                                            ),
                                          ),

                                          contentPadding: EdgeInsets.symmetric(
                                            horizontal: 16,
                                          ),
                                        ),
                                        onTap: () async {
                                          final DateTime? pickedDate =
                                              await showDatePicker(
                                                context: context,
                                                initialDate: DateTime.now(),
                                                firstDate: DateTime(2020),
                                                lastDate: DateTime.now(),
                                              );
                                          if (pickedDate != null &&
                                              pickedDate.isAfter(
                                                DateTime.now(),
                                              )) {
                                            CustomMessage.show(
                                              context,
                                              message:
                                                  'يجب اختيار تواريخ ماضية وليس مستقبلية.',
                                            );
                                          } else if (pickedDate != null) {
                                            setState(() {
                                              selectedDate = pickedDate;
                                            });
                                          }
                                        },
                                        controller: TextEditingController(
                                          text:
                                              selectedDate != null
                                                  ? DateFormat(
                                                    'yyyy-MM-dd',
                                                  ).format(selectedDate!)
                                                  : '',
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
                );
              },
            ),
            actions: [
              // زر الإلغاء
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.black,
                    backgroundColor: TColors.gray3Color,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  ),
                  child: Text('إلغاء'),
                ),
              ),
              SizedBox(width: 16),
              // زر الموافق
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: ElevatedButton(
                  onPressed: () {
                    // تحديث القيم الفعلية عند الضغط على "موافق"

                    // التحقق من وجود منتجات مطابقة
                    final filteredProducts =
                        allProducts.where((product) {
                          bool matchesPrice =
                              product.price >= minPrice &&
                              product.price <= maxPrice;
                          bool matchesHashtag = true;
                          if (hashtagQuery != null &&
                              hashtagQuery!.isNotEmpty) {
                            matchesHashtag = product.productName.contains(
                              hashtagQuery!.replaceAll('#', ''),
                            );
                          }
                          bool matchesDate = true;
                          if (selectedDate != null) {
                            matchesDate =
                                DateFormat(
                                  'yyyy-MM-dd',
                                ).format(product.createdAt) ==
                                DateFormat('yyyy-MM-dd').format(selectedDate!);
                          }
                          return matchesPrice && matchesHashtag && matchesDate;
                        }).toList();

                    if (filteredProducts.isEmpty) {
                      CustomMessage.show(
                        context,
                        message: 'لا يوجد منتجات مطابقة. ابحث عن منتج آخر.',
                        color: TColors.primary,
                      );
                    } else {
                      onApplyFilters(
                        selectedSortBy,
                        hashtagQuery,
                        minPrice,
                        maxPrice,
                        selectedDate,
                      );
                      CustomMessage.show(context, message: 'تم التطبيق بنجاح!');
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: TColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  ),
                  child: CustomText(title: 'موافق'),
                ),
              ),
            ],
            actionsAlignment: MainAxisAlignment.center,
          ),
        );
      },
    );
  }
}
