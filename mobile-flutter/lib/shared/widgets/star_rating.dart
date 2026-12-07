import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:flutter/material.dart';

/// Cinq étoiles (demi-étoiles comprises).
class StarRating extends StatelessWidget {
  const StarRating({super.key, required this.value, this.size = 14});

  final double value;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.warning;
    return Semantics(
      label: '${value.toStringAsFixed(1)} sur 5',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 1; i <= 5; i++)
              Icon(
                value >= i ? Icons.star : (value >= i - 0.5 ? Icons.star_half : Icons.star_border),
                size: size,
                color: color,
              ),
          ],
        ),
      ),
    );
  }
}
