import 'package:flutter/material.dart';

class CustomTextField extends StatefulWidget {
  final String? labelText;
  final String? hintText;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final int? maxLength;
  final bool? obscureText;
  final TextInputType? keyboardType;
  final double width; // الحجم الافتراضي
  final double height; // الحجم الافتراضي
  final TextEditingController? controller; // الكنترولر الاختياري
  final IconData? prefixIcon; // أيقونة في بداية الحقل
  final IconData? suffixIcon; // أيقونة في نهاية الحقل
  final bool filled; // هل الحقل مملوء بلون؟
  final Color? fillColor; // لون التعبئة
  final Color? iconColor; // لون الأيقونات
  final Color? labelTextColor; // لون نص labelText
  final Color? hintTextColor; // لون نص hintText
  final int? maxLines; // عدد الأسطر (اختياري)
  final FocusNode? focusNode; // إضافة FocusNode كمعامل اختياري

  CustomTextField({
    required this.labelText,
    this.keyboardType,
    this.obscureText,
    this.hintText,
    this.validator,
    this.onChanged,
    this.maxLength,
    this.width = 350, // القيمة الافتراضية
    this.height = 70, // القيمة الافتراضية
    this.controller, // الكنترولر الاختياري
    this.prefixIcon, // أيقونة في بداية الحقل
    this.suffixIcon, // أيقونة في نهاية الحقل
    this.filled = true, // القيمة الافتراضية
    this.fillColor = Colors.white10, // لون التعبئة الافتراضي (رمادي فاتح)
    this.iconColor = Colors.white, // لون الأيقونات الافتراضي
    this.labelTextColor = Colors.white, // لون labelText الافتراضي
    this.hintTextColor = Colors.white70, // لون hintText الافتراضي
    this.maxLines = 1, // عدد الأسطر الافتراضي
    this.focusNode, // إضافة FocusNode كمعامل اختياري
  });

  @override
  _CustomTextFieldState createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late bool _isObscure;

  @override
  void initState() {
    super.initState();
    _isObscure =
        widget.obscureText ?? false; // Initialize based on the passed value
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      child: TextFormField(
        textAlign: TextAlign.right,
        controller: widget.controller, // استخدام الكنترولر إذا كان محددًا
        focusNode: widget.focusNode, // تعيين FocusNode إذا تم تمريره
        decoration: InputDecoration(
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide(color: Colors.green),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide(color: Colors.green),
            // لون الحدود عند التركيز
          ),
          prefixIcon:
              widget.prefixIcon != null
                  ? Icon(widget.prefixIcon, color: widget.iconColor)
                  : null, // أيقونة في بداية الحقل
          suffixIcon:
              widget.obscureText == true
                  ? IconButton(
                    icon: Icon(
                      _isObscure ? Icons.visibility_off : Icons.visibility,
                      color: widget.iconColor,
                    ),
                    onPressed: () {
                      setState(() {
                        _isObscure = !_isObscure; // Toggle visibility
                      });
                    },
                  )
                  : widget.suffixIcon != null
                  ? Icon(widget.suffixIcon, color: widget.iconColor)
                  : null, // أيقونة في نهاية الحقل
          labelText: widget.labelText,
          labelStyle: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: widget.labelTextColor,
          ),
          hintText: widget.hintText,
          hintStyle: TextStyle(color: widget.hintTextColor),
          filled: widget.filled, // هل الحقل مملوء بلون؟
          fillColor: widget.fillColor, // لون التعبئة
        ),
        style: TextStyle(color: Colors.white),
        autocorrect: true,
        obscureText: widget.obscureText == true ? _isObscure : false,
        maxLength: widget.maxLength,
        keyboardType: widget.keyboardType,
        validator: widget.validator,
        onChanged: widget.onChanged,
        maxLines: widget.maxLines, // عدد الأسطر
      ),
    );
  }
}
