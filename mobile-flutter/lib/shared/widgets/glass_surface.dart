import 'dart:ui';

import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:flutter/material.dart';

/// Surface translucide floutée (effet verre « glacé »).
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = 20,
    this.blur = 20,
    this.strong = false,
  });

  final Widget child;
  final double borderRadius;
  final double blur;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(borderRadius);
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: strong ? colors.glassStrong : colors.glass,
            borderRadius: radius,
            border: Border.all(color: colors.glassBorder),
          ),
          child: child,
        ),
      ),
    );
  }
}
