import 'package:beninconnect/core/theme/app_colors.dart';
import 'package:flutter/painting.dart';

/// Ombres en relief et halos colorés.
abstract final class AppShadows {
  // Ombres légères : réglage central de tout le relief de l'app.
  static const _offsets = [0.0, 1.0, 2.0, 4.0];
  static const _blurs = [0.0, 4.0, 8.0, 14.0];
  static const _alphas = [0.0, 0.05, 0.06, 0.08];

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
          color: color.withValues(alpha: 0.25),
          offset: const Offset(0, 3),
          blurRadius: radius * 0.8,
        ),
      ];
}
