import 'package:flutter/material.dart';

/// Reflet blanc en haut d'une surface (effet verre / relief).
class TopHighlight extends StatelessWidget {
  const TopHighlight({super.key, this.heightFactor = 0.5, this.opacity = 0.5});

  final double heightFactor;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: FractionallySizedBox(
          alignment: Alignment.topCenter,
          heightFactor: heightFactor,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: 0.45 * opacity),
                  Colors.white.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
