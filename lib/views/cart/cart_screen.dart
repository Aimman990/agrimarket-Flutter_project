import 'package:agrimarket/views/widgets/custom_widget/cicons.dart';
import 'package:agrimarket/views/widgets/custom_widget/cmsg.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:agrimarket/views/cart/widget/cart_provider.dart';
import 'package:agrimarket/controller/order_controller.dart';
import 'package:agrimarket/models/order.dart';
import 'package:vibration/vibration.dart';
import '../constants/colors.dart';

class CartPage extends StatefulWidget {
  @override
  _CartPageState createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final OrderController _orderController = OrderController();
  bool _isLoading = false;
  final TextEditingController _notesController = TextEditingController();
  late FocusNode _notesFocusNode; // إضافة FocusNode

  @override
  void initState() {
    super.initState();
    Provider.of<CartProvider>(context, listen: false).loadCartItems();
    _notesFocusNode = FocusNode(); // تهيئة FocusNode
  }

  @override
  void dispose() {
    _notesFocusNode.dispose(); // التخلص من FocusNode
    _notesController.dispose();
    super.dispose();
  }

  // تحديث الكمية
  Future<void> _updateQuantity(int index, int newQuantity) async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final order = cartProvider.cartItems[index];

    // التحقق من أن الكمية لا تتجاوز الحد الأقصى المتوفر
    if (newQuantity > order['availableQuantity']) {
      CustomMessage.show(
        context,
        message:
            "الكمية غير كافية. يوجد في المخزون فقط ${order['availableQuantity']}",
        color: TColors.error,
      );
      return;
    }

    if (newQuantity < 1) return;

    try {
      // طباعة السعر والكمية قبل الحساب
      final price = order['price'] ?? 0; // سعر الوحدة
      print("Price: $price");
      print("New Quantity: $newQuantity");

      // تحديث الكمية
      cartProvider.updateQuantity(index, newQuantity);

      // حساب الإجمالي الجديد
      final totalAmount = price * newQuantity;
      print("Calculated Total Amount: $totalAmount");

      // تحديث الإجمالي في مزود البيانات
      cartProvider.updateTotalAmount(index, totalAmount);

      // التحقق من تحديث واجهة المستخدم
      setState(() {});
    } catch (e) {
      print("Error during update: ${e.toString()}");
      CustomMessage.show(
        context,
        message: "فشل التحديث: ${e.toString()}",
        color: TColors.error,
      );
    }
  }

  // حذف عنصر من السلة
  Future<void> _removeItem(int index) async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    try {
      cartProvider.removeFromCart(index);
      CustomMessage.show(context, message: "تم الحذف بنجاح");
    } catch (e) {
      CustomMessage.show(
        context,
        message: "فشل الحذف: ${e.toString()}",
        color: TColors.error,
      );
    }
  }

  // تأكيد الطلب
  Future<void> _confirmOrder() async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    try {
      setState(() => _isLoading = true);

      for (int i = 0; i < cartProvider.cartItems.length; i++) {
        final order = cartProvider.cartItems[i];
        if (order['orderId'] == null || order['orderId'] <= 0) {
          final createdOrder = await _orderController.createOrder(
            Order.fromJson(order),
          );
          if (createdOrder) {
            cartProvider.updateOrderId(
              i,
              DateTime.now().millisecondsSinceEpoch,
            );
          }
        } else {
          await _orderController.updateOrder(Order.fromJson(order));
        }
      }

      cartProvider.clearCart();
      CustomMessage.show(
        context,
        message: "تم تأكيد ${cartProvider.cartItems.length} طلب بنجاح",
      );
    } catch (e) {
      CustomMessage.show(
        context,
        message: "فشل التأكيد: ${e.toString()}",
        color: TColors.error,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // تصميم صفحة السلة الفارغة
  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 200,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 20),
          Text(
            "السلة فارغة",
            style: TextStyle(
              fontSize: 24,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "اضف بعض المنتجات لتظهر هنا",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final canPop = ModalRoute.of(context)?.canPop ?? false;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(60.0),
          child: Container(
            decoration: BoxDecoration(
              color: TColors.primary,
              borderRadius: const BorderRadius.only(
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
                "السلة",
                style: TextStyle(fontFamily: 'ar', fontSize: 25),
              ),

              leading:
                  canPop
                      ? IconButton(
                        icon: Icon(Icons.arrow_back),
                        onPressed: () => Navigator.pop(context),
                      )
                      : null, // زر الرجوع يظهر فقط إذا كان بالإمكان العودة
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),
          ),
        ),
        body:
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : Column(
                  children: [
                    Expanded(
                      child:
                          cartProvider.cartItems.isEmpty
                              ? _buildEmptyCart()
                              : RefreshIndicator(
                                onRefresh: () async {
                                  await cartProvider.loadCartItems();
                                },
                                child: SingleChildScrollView(
                                  child: Column(
                                    children: [
                                      // كارد المنتجات مع العنوان
                                      Card(
                                        elevation: 1,
                                        margin: const EdgeInsets.all(16),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            32,
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            // عنوان البطاقة
                                            Padding(
                                              padding: const EdgeInsets.all(16),
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    Icons.shopping_cart,
                                                    color: TColors.secondry,
                                                    size: 24,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    "المنتجات المضافة",
                                                    style: TextStyle(
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: TColors.secondry,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const Divider(height: 1),
                                            // قائمة المنتجات
                                            Column(
                                              children: List.generate(cartProvider.cartItems.length, (
                                                index,
                                              ) {
                                                final order =
                                                    cartProvider
                                                        .cartItems[index];
                                                final productName =
                                                    order['productName'] ??
                                                    'غير متوفر';
                                                final productImages =
                                                    order['productImages'] ??
                                                    [];
                                                final price =
                                                    order['totalAmount']
                                                        ?.toStringAsFixed(2) ??
                                                    '0.00';
                                                return Column(
                                                  children: [
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                            12,
                                                          ),
                                                      child: Stack(
                                                        children: [
                                                          Row(
                                                            children: [
                                                              // الصورة
                                                              ClipRRect(
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                      16,
                                                                    ),
                                                                child:
                                                                    productImages
                                                                            .isEmpty
                                                                        ? Container(
                                                                          width:
                                                                              80,
                                                                          height:
                                                                              80,
                                                                          color:
                                                                              Colors.grey[200],
                                                                          child: const Icon(
                                                                            Icons.error_outline,
                                                                            color:
                                                                                Colors.red,
                                                                            size:
                                                                                40,
                                                                          ),
                                                                        )
                                                                        : Image.network(
                                                                          productImages
                                                                              .first,
                                                                          width:
                                                                              80,
                                                                          height:
                                                                              80,
                                                                          fit:
                                                                              BoxFit.fill,
                                                                          errorBuilder: (
                                                                            context,
                                                                            error,
                                                                            stackTrace,
                                                                          ) {
                                                                            return Container(
                                                                              width:
                                                                                  80,
                                                                              height:
                                                                                  80,
                                                                              color:
                                                                                  Colors.grey[200],
                                                                              child: const Icon(
                                                                                Icons.error_outline,
                                                                                color:
                                                                                    Colors.red,
                                                                                size:
                                                                                    40,
                                                                              ),
                                                                            );
                                                                          },
                                                                        ),
                                                              ),
                                                              const SizedBox(
                                                                width: 10,
                                                              ),
                                                              // التفاصيل
                                                              Expanded(
                                                                child: Padding(
                                                                  padding:
                                                                      const EdgeInsets.all(
                                                                        8.0,
                                                                      ),
                                                                  child: Column(
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    children: [
                                                                      Text(
                                                                        productName,
                                                                        style: const TextStyle(
                                                                          fontSize:
                                                                              20,
                                                                          fontWeight:
                                                                              FontWeight.bold,
                                                                          color:
                                                                              TColors.primary,
                                                                        ),
                                                                      ),
                                                                      const SizedBox(
                                                                        height:
                                                                            5,
                                                                      ),
                                                                      Text(
                                                                        '$price ر.س',
                                                                        style: TextStyle(
                                                                          fontSize:
                                                                              16,
                                                                          color:
                                                                              Colors.grey[600],
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ),
                                                              // كمية المنتج
                                                              Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .min,
                                                                children: [
                                                                  // زر الزيادة
                                                                  Container(
                                                                    height: 40,
                                                                    width: 40,
                                                                    decoration: BoxDecoration(
                                                                      color:
                                                                          TColors
                                                                              .primary,
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                            16,
                                                                          ),
                                                                    ),
                                                                    child: IconButton(
                                                                      icon: const Icon(
                                                                        Icons
                                                                            .add,
                                                                        size:
                                                                            22,
                                                                        color:
                                                                            Colors.white,
                                                                      ),
                                                                      onPressed: () {
                                                                        Vibration.vibrate(
                                                                          duration:
                                                                              30,
                                                                        ); // تفعيل الاهتزاز لمدة 30 ميلي ثاني
                                                                        _updateQuantity(
                                                                          index,
                                                                          order['quantity'] +
                                                                              1,
                                                                        );
                                                                      },
                                                                    ),
                                                                  ),
                                                                  Padding(
                                                                    padding:
                                                                        const EdgeInsets.symmetric(
                                                                          horizontal:
                                                                              8,
                                                                        ),
                                                                    child: Text(
                                                                      order['quantity']
                                                                          .toString(),
                                                                      style: const TextStyle(
                                                                        fontSize:
                                                                            16,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  // زر النقصان
                                                                  Container(
                                                                    height: 40,
                                                                    width: 40,
                                                                    decoration: BoxDecoration(
                                                                      color: TColors
                                                                          .primary
                                                                          .withOpacity(
                                                                            0.3,
                                                                          ),
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                            16,
                                                                          ),
                                                                    ),
                                                                    child: IconButton(
                                                                      icon: const Icon(
                                                                        Icons
                                                                            .remove,
                                                                        size:
                                                                            22,
                                                                        color:
                                                                            TColors.black,
                                                                      ),
                                                                      onPressed: () {
                                                                        Vibration.vibrate(
                                                                          duration:
                                                                              30,
                                                                        ); // تفعيل الاهتزاز لمدة 30 ميلي ثاني
                                                                        _updateQuantity(
                                                                          index,
                                                                          order['quantity'] -
                                                                              1,
                                                                        );
                                                                      },
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                          // أيقونة الحذف
                                                          Positioned(
                                                            top: 0,
                                                            right: 0,
                                                            child: GestureDetector(
                                                              onTap:
                                                                  () =>
                                                                      _removeItem(
                                                                        index,
                                                                      ),
                                                              child: Container(
                                                                padding:
                                                                    const EdgeInsets.all(
                                                                      6,
                                                                    ),
                                                                decoration: BoxDecoration(
                                                                  color:
                                                                      Colors
                                                                          .red,

                                                                  shape:
                                                                      BoxShape
                                                                          .circle,
                                                                ),
                                                                child: const Icon(
                                                                  Icons.close,
                                                                  size: 12,
                                                                  color:
                                                                      Colors
                                                                          .white,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    if (index !=
                                                        cartProvider
                                                                .cartItems
                                                                .length -
                                                            1)
                                                      const Divider(
                                                        height: 1,
                                                        thickness: 1,
                                                        indent: 16,
                                                        endIndent: 16,
                                                      ),
                                                  ],
                                                );
                                              }),
                                            ),
                                          ],
                                        ),
                                      ),
                                      // كارد الملاحظات المنفصل
                                      Card(
                                        elevation: 1,
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 8,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            32,
                                          ), // انحناء خلفية الـ Card
                                        ),
                                        color:
                                            Colors
                                                .white, // خلفية الـ Card بيضاء
                                        child: Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Icon(
                                                    Icons.note_alt_outlined,
                                                    color: TColors.secondry,
                                                    size: 24,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    "ملاحظات على الطلب",
                                                    style: TextStyle(
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: TColors.secondry,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 12),
                                              const Divider(
                                                height: 1,
                                                thickness: 1,
                                                indent: 16,
                                                endIndent: 16,
                                              ),
                                              const SizedBox(height: 12),

                                              TextField(
                                                controller: _notesController,
                                                focusNode:
                                                    _notesFocusNode, // ربط FocusNode مع الحقل
                                                decoration: InputDecoration(
                                                  hintText:
                                                      "هل هناك شئ تريد ان تخبرنا به؟",
                                                  hintStyle: TextStyle(
                                                    color: Colors.grey[500],
                                                  ),
                                                  filled: true,
                                                  fillColor:
                                                      TColors
                                                          .softGrey, // خلفية حقل النص بلون رمادي فاتح
                                                  border:
                                                      InputBorder
                                                          .none, // إزالة الحدود الافتراضية
                                                  focusedBorder: OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          32,
                                                        ), // انحناء الحدود عند التركيز
                                                    borderSide: BorderSide(
                                                      color:
                                                          TColors
                                                              .primary, // حدود عند التركيز
                                                    ),
                                                  ),
                                                  enabledBorder: OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          32,
                                                        ), // انحناء الحدود عند عدم التركيز
                                                    borderSide:
                                                        BorderSide
                                                            .none, // إزالة الحدود عند عدم التركيز
                                                  ),
                                                  contentPadding:
                                                      const EdgeInsets.all(16),
                                                ),
                                                maxLines: 4,
                                                onTap: () {
                                                  // طلب التركيز على الحقل مباشرة
                                                  FocusScope.of(
                                                    context,
                                                  ).requestFocus(
                                                    _notesFocusNode,
                                                  );
                                                },
                                                onTapOutside: (event) {
                                                  // إلغاء التركيز عند الضغط خارج الحقل
                                                  FocusScope.of(
                                                    context,
                                                  ).unfocus();
                                                },

                                                textCapitalization:
                                                    TextCapitalization
                                                        .sentences,
                                                keyboardType:
                                                    TextInputType.multiline,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                    ),
                    if (cartProvider.cartItems.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.2),
                              spreadRadius: 1,
                              blurRadius: 5,
                              offset: const Offset(0, -2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  "المجموع:",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: TColors.secondry,
                                  ),
                                ),
                                Text(
                                  "${cartProvider.totalAmount.toStringAsFixed(2)} ر.س",
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: TColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  Vibration.vibrate(
                                    duration: 30,
                                  ); // تفعيل الاهتزاز لمدة 30 ميلي ثانية
                                  _confirmOrder;
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: TColors.primary,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(32),
                                  ),
                                ),
                                child: const Text(
                                  "تأكيد الطلب",
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.white,
                                  ),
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
  }
}
