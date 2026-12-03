import 'package:flutter/painting.dart';

/// Échelle typographique (Inter). La couleur est appliquée par les widgets.
abstract final class AppTextStyles {
  static const fontFamily = 'Inter';

  static const h1 = TextStyle(fontFamily: fontFamily, fontSize: 28, height: 34 / 28, fontWeight: FontWeight.w700);
  static const h2 = TextStyle(fontFamily: fontFamily, fontSize: 22, height: 28 / 22, fontWeight: FontWeight.w700);
  static const h3 = TextStyle(fontFamily: fontFamily, fontSize: 18, height: 24 / 18, fontWeight: FontWeight.w600);
  static const body = TextStyle(fontFamily: fontFamily, fontSize: 15, height: 22 / 15, fontWeight: FontWeight.w400);
  static const label = TextStyle(fontFamily: fontFamily, fontSize: 13, fontWeight: FontWeight.w600);
  static const caption = TextStyle(fontFamily: fontFamily, fontSize: 13, fontWeight: FontWeight.w400);
  static const button = TextStyle(fontFamily: fontFamily, fontSize: 16, fontWeight: FontWeight.w600);
}
