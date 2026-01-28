import 'package:agrimarket/views/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchBar1 extends StatefulWidget {
  final Function(String) onSearch;
  final List<String> allProducts; // قائمة المنتجات للاقتراحات
  final VoidCallback onFilterPressed; // دالة تنفيذ الفلترة

  const SearchBar1({
    required this.onSearch,
    required this.allProducts,
    required this.onFilterPressed,
  });

  @override
  _SearchBar1State createState() => _SearchBar1State();
}

class _SearchBar1State extends State<SearchBar1> {
  // دالة لتوحيد النصوص
  static String normalizeText(String text) {
    if (text.isEmpty) return text;
    return text
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll('ئ', 'ي')
        .replaceAll('ؤ', 'و')
        .trim()
        .toLowerCase();
  }

  // قائمة لتخزين سجل البحث
  List<String> searchHistory = [];
  TextEditingController _searchController = TextEditingController();
  FocusNode _focusNode = FocusNode(); // مراقبة حالة التركيز

  @override
  void initState() {
    super.initState();
    loadSearchHistory(); // تحميل سجل البحث من SharedPreferences عند بدء الصفحة
    _focusNode.addListener(_onFocusChange); // استماع لتغييرات التركيز
  }

  @override
  void dispose() {
    _focusNode.dispose(); // إزالة المستمع عند التخلص من الـ widget
    super.dispose();
  }

  // تحميل سجل البحث من SharedPreferences
  Future<void> loadSearchHistory() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      searchHistory = prefs.getStringList('searchHistory') ?? [];
    });
  }

  // حفظ سجل البحث في SharedPreferences
  Future<void> saveSearchHistory() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('searchHistory', searchHistory);
  }

  // إضافة عنصر إلى سجل البحث
  void addToSearchHistory(String query) {
    String normalizedQuery = normalizeText(query); // توحيد النص قبل الإضافة
    if (!searchHistory.contains(normalizedQuery)) {
      setState(() {
        searchHistory.insert(
          0,
          normalizedQuery,
        ); // إضافة العنصر إلى بداية القائمة
        if (searchHistory.length > 10) {
          searchHistory
              .removeLast(); // حذف أقدم عنصر إذا تجاوزت القائمة 10 عناصر
        }
      });
      saveSearchHistory(); // حفظ التغييرات في SharedPreferences
    }
  }

  // حذف عنصر من سجل البحث
  void removeFromSearchHistory(String query) {
    String normalizedQuery = normalizeText(query); // توحيد النص قبل الحذف
    setState(() {
      searchHistory.remove(normalizedQuery);
    });
    saveSearchHistory(); // تحديث السجل بعد الحذف
  }

  // حذف جميع العناصر من سجل البحث
  void clearSearchHistory() {
    setState(() {
      searchHistory.clear();
    });
    saveSearchHistory(); // تحديث السجل بعد الحذف
  }

  // استماع لتغييرات التركيز
  void _onFocusChange() {
    setState(() {}); // تحديث الواجهة عند تغيير حالة التركيز
  }

  // إغلاق الكيبورد
  void _closeKeyboard() {
    FocusScope.of(context).unfocus(); // إغلاق الكيبورد
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior:
          HitTestBehavior
              .opaque, // يسمح بتمرير النقرات إلى العناصر الفرعية إذا لزم الأمر
      onTap: _closeKeyboard,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // سجل البحث (يظهر فقط عند التركيز أو عند كتابة نص)
            if (_focusNode.hasFocus && searchHistory.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // زر "حذف الكل"
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "سجل البحث",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        GestureDetector(
                          onTap: clearSearchHistory,
                          child: Text(
                            "حذف الكل",
                            style: TextStyle(
                              fontSize: 12,
                              color: TColors.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    // عرض سجل البحث كأزرار
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          searchHistory.map((query) {
                            return InkWell(
                              onTap: () {
                                widget.onSearch(
                                  query,
                                ); // تنفيذ البحث عند الضغط على النص
                                addToSearchHistory(query);
                                _closeKeyboard(); // إغلاق الكيبورد
                              },
                              child: Chip(
                                label: Text(
                                  query,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.black,
                                  ),
                                ),
                                backgroundColor: Colors.grey[200],
                                deleteIcon: Icon(
                                  Icons.close,
                                  size: 16,
                                  color: TColors.error,
                                ),
                                onDeleted: () => removeFromSearchHistory(query),
                              ),
                            );
                          }).toList(),
                    ),
                  ],
                ),
              ),
            // شريط البحث
            Container(
              height: 60.0,
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TypeAheadField<String>(
                      controller: _searchController,
                      focusNode: _focusNode,
                      builder: (context, controller, focusNode) {
                        return TextField(
                          controller: controller,
                          focusNode: focusNode,
                          cursorColor: TColors.primary,
                          decoration: InputDecoration(
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.only(
                                topRight: Radius.circular(32),
                                bottomRight: Radius.circular(32),
                              ),
                              borderSide: BorderSide(color: TColors.primary),
                            ),
                            labelText: 'ابحث عن منتج...',
                            labelStyle: TextStyle(
                              color: TColors.primary.withOpacity(0.5),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.only(
                                topRight: Radius.circular(32),
                                bottomRight: Radius.circular(32),
                              ),
                              borderSide: BorderSide(color: TColors.primary),
                            ),
                            prefixIcon: Icon(
                              Icons.search,
                              color: TColors.primary,
                            ),
                            fillColor: TColors.white,
                            filled: true,
                          ),
                          textInputAction: TextInputAction.search,
                          onSubmitted: (query) {
                            String normalizedQuery = normalizeText(
                              query,
                            ); // توحيد النص قبل البحث
                            if (normalizedQuery.isNotEmpty) {
                              widget.onSearch(normalizedQuery);
                              addToSearchHistory(normalizedQuery);
                              _closeKeyboard(); // إغلاق الكيبورد
                            }
                          },
                        );
                      },
                      suggestionsCallback: (pattern) async {
                        String normalizedPattern = normalizeText(
                          pattern,
                        ); // توحيد النص للبحث
                        if (normalizedPattern.isEmpty) {
                          return []; // لا تظهر اقتراحات إذا كان النص فارغًا
                        }
                        // دمج المنتجات المقترحة مع سجل البحث
                        List<String> filteredProducts =
                            widget.allProducts
                                .where(
                                  (product) => normalizeText(
                                    product,
                                  ).contains(normalizedPattern),
                                )
                                .toList();
                        return filteredProducts; // إرجاع الاقتراحات فقط
                      },
                      itemBuilder: (context, suggestion) {
                        return Directionality(
                          textDirection: TextDirection.rtl,
                          child: Container(
                            decoration: BoxDecoration(
                              color: TColors.softGrey, // خلفية خضراء خفيفة
                              borderRadius: BorderRadius.circular(
                                32,
                              ), // حواف منحنية
                            ),
                            margin: EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                              title: Text(
                                suggestion,
                                style: TextStyle(color: TColors.secondry),
                              ),
                            ),
                          ),
                        );
                      },
                      onSelected: (suggestion) {
                        String normalizedSuggestion = normalizeText(
                          suggestion,
                        ); // توحيد النص عند الاختيار
                        widget.onSearch(normalizedSuggestion);
                        addToSearchHistory(normalizedSuggestion);
                        _searchController.text = suggestion; // تحديث نص الحقل
                        _closeKeyboard(); // إغلاق الكيبورد
                      },
                      hideOnEmpty:
                          true, // إخفاء الاقتراحات إذا كانت القائمة فارغة
                      hideOnError: true, // إخفاء الاقتراحات إذا حدث خطأ
                      retainOnLoading: false, // إخفاء الاقتراحات أثناء التحميل
                      decorationBuilder: (context, child) {
                        return Container(
                          decoration: BoxDecoration(
                            color: TColors.softGrey, // خلفية خضراء خفيفة
                            borderRadius: BorderRadius.only(
                              bottomRight: Radius.circular(32),
                              topRight: Radius.circular(32),
                            ), // حواف منحنية
                          ),
                          child: child,
                        );
                      },
                    ),
                  ),
                  SizedBox(width: 1),
                  // زر الفلترة
                  Container(
                    width: 60,
                    height: 60, // نفس ارتفاع حقل البحث
                    decoration: BoxDecoration(
                      color: Colors.white, // خلفية بيضاء
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(32),
                        bottomLeft: Radius.circular(32),
                      ), // حواف منحنية من الجهة اليسرى
                      border: Border.all(
                        color: TColors.primary, // حدود خضراء
                        width: 1,
                      ),
                    ),
                    child: IconButton(
                      icon: Icon(
                        Icons.filter_list_alt,
                        color: TColors.primary,
                        size: 32,
                      ),
                      onPressed: widget.onFilterPressed,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
