import 'package:flutter/material.dart';

// ignore: must_be_immutable
class CustomText extends StatelessWidget {
  var title;
  final TextAlign? textAlign;
  final Color? color;
  final FontWeight? weight;
  final double? size;
  CustomText({
    Key? key,
    required this.title,
    this.textAlign,
    this.color,
    this.size,
    this.weight,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      textAlign: textAlign ?? TextAlign.right,
      style: TextStyle(
          color: color, fontSize: size, fontWeight: weight, fontFamily: "ar"),
    );
  }
}
