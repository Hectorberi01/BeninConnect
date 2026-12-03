import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Dimensions communes de la mise en page.
abstract final class LayoutMetrics {
  static const tabBarHeight = 68.0;
  static const tabBarMinBottomGap = 12.0;
  static const formMaxWidth = 560.0;

  /// Distance entre le bas de l'écran et la barre d'onglets flottante.
  static double tabBarBottomGap(BuildContext context) =>
      math.max(MediaQuery.paddingOf(context).bottom, tabBarMinBottomGap);

  /// Marge à laisser sous une liste pour ne pas passer sous la barre d'onglets.
  static double tabBarSpace(BuildContext context) =>
      tabBarHeight + tabBarBottomGap(context) + 16;
}
