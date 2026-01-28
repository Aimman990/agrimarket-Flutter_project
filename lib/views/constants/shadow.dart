import 'package:flutter/material.dart';

import 'colors.dart';

class TShadowStyle {
  static final verticalProductShadow = BoxShadow(
    color: TColors.darkergrey.withOpacity(0.1),
    blurRadius: 50,
    spreadRadius: 7,
    offset: const Offset(2, 0),
  );

  static final horizontalProductShadow = BoxShadow(
    color: TColors.darkergrey.withOpacity(0.1),
    blurRadius: 50,
    spreadRadius: 7,
    offset: const Offset(0, 2),
  );

  static final shadobottom = BoxShadow(
    color: TColors.light, // لون الظل
    spreadRadius: 1, // مدى انتشار الظل
    blurRadius: 5, // مدى ضبابية الظل
    offset: Offset(0, -7),
  ); // اتجاه الظل (صعودًا)
}
