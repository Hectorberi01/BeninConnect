import 'package:flutter/material.dart';

/// Cœur qui apparaît puis disparaît (double appui pour aimer).
class LikeBurst extends StatelessWidget {
  const LikeBurst({super.key, required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: animation,
        builder: (_, _) {
          final t = animation.value;
          // Apparition rapide, maintien, puis fondu.
          final opacity = t < 0.6 ? 1.0 : (1 - (t - 0.6) / 0.4).clamp(0.0, 1.0);
          final scale = 0.4 + 0.6 * Curves.elasticOut.transform((t / 0.6).clamp(0.0, 1.0));
          return Opacity(
            opacity: t == 0 ? 0 : opacity,
            child: Transform.scale(
              scale: scale,
              child: const Icon(Icons.favorite, size: 96, color: Colors.white),
            ),
          );
        },
      ),
    );
  }
}
