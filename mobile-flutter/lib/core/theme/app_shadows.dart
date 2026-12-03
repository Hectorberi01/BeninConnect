import 'package:beninconnect/core/theme/app_colors.dart';
import 'package:flutter/painting.dart';

/// Ombres en relief et halos colorés.
abstract final class AppShadows {
  static const _offsets = [0.0, 3.0, 8.0, 14.0];
  static const _blurs = [0.0, 10.0, 20.0, 30.0];
  static const _alphas = [0.0, 0.08, 0.11, 0.18];

  /// Relief de niveau 1 à 3.
  static List<BoxShadow> depth(AppColors colors, [int level = 1]) => [
        BoxShadow(
          color: colors.shadow.withValues(alpha: _alphas[level]),
          offset: Offset(0, _offsets[level]),
          blurRadius: _blurs[level],
        ),
      ];

  /// Halo coloré (bouton principal, bouton central).
  static List<BoxShadow> glow(Color color, [double radius = 14]) => [
        BoxShadow(
          color: color.withValues(alpha: 0.55),
          offset: const Offset(0, 6),
          blurRadius: radius * 1.4,
        ),
      ];
}
