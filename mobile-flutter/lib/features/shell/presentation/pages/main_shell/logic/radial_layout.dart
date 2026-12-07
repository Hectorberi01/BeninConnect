import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Positions des entrées sur un arc au-dessus du bouton « + ».
abstract final class RadialLayout {
  static const maxRadius = 140.0;

  /// Centre de l'arc relevé au-dessus du bouton : les libellés ne passent pas sous la barre.
  static const lift = 56.0;

  /// Demi-largeur d'une entrée et marge au bord de l'écran.
  static const _halfItem = 44.0;
  static const _edge = 4.0;

  /// Ouverture de l'arc : 120° jusqu'à 4 entrées, 150° au-delà (libellés espacés).
  static double spanDegrees(int count) => count <= 4 ? 120 : 150;

  /// Rayon qui garde les entrées extrêmes dans l'écran.
  static double radiusFor(double screenWidth, int count) {
    final edgeAngle = (90 - spanDegrees(count) / 2) * math.pi / 180;
    final fit = (screenWidth / 2 - _halfItem - _edge) / math.cos(edgeAngle);
    return math.min(maxRadius, fit);
  }

  /// Décalage de chaque entrée par rapport au centre du bouton (dy négatif : vers le haut).
  static List<Offset> offsets(int count, {double radius = maxRadius}) {
    if (count <= 0) return const [];
    if (count == 1) return [Offset(0, -radius - lift)];
    final span = spanDegrees(count);
    final start = 90 + span / 2;
    final step = span / (count - 1);
    return [
      for (var i = 0; i < count; i++)
        Offset.fromDirection(-(start - step * i) * math.pi / 180, radius) - const Offset(0, lift),
    ];
  }

  /// Intervalle d'animation de l'entrée i (apparition en cascade).
  static Interval intervalOf(int index, int count) {
    final stagger = count > 4 ? 0.06 : 0.08;
    final start = (index * stagger).clamp(0.0, 0.5);
    return Interval(start, (start + 0.6).clamp(0.0, 1.0));
  }
}
