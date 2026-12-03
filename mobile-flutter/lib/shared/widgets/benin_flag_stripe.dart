import 'package:beninconnect/core/theme/benin_colors.dart';
import 'package:flutter/material.dart';

/// Bande aux couleurs du drapeau béninois.
class BeninFlagStripe extends StatelessWidget {
  const BeninFlagStripe({super.key, this.width = 72, this.height = 6});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: SizedBox(
        width: width,
        height: height,
        child: const Row(
          children: [
            Expanded(child: ColoredBox(color: BeninColors.green)),
            Expanded(child: ColoredBox(color: BeninColors.yellow)),
            Expanded(child: ColoredBox(color: BeninColors.red)),
          ],
        ),
      ),
    );
  }
}
