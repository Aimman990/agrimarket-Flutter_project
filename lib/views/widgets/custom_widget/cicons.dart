import 'package:flutter/material.dart';

class CustomIcon extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final double? size;
  final VoidCallback? onPressed;
  final bool hasOnPressed;
  CustomIcon({
    Key? key,
    required this.icon,
    this.color,
    this.size,
    this.onPressed,
  })  : hasOnPressed = onPressed != null,
        super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: hasOnPressed ? onPressed : null,
      child: Icon(
        icon,
        color: color ,
        size: size ?? 30.0,
      ),
    );
  }
}
