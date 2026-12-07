import 'dart:ui' show ImageFilter;

import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/features/shell/presentation/pages/main_shell/logic/create_menu_item.dart';
import 'package:beninconnect/features/shell/presentation/pages/main_shell/logic/radial_layout.dart';
import 'package:beninconnect/features/shell/presentation/pages/main_shell/widgets/radial_menu_button.dart';
import 'package:flutter/material.dart';

/// Menu radial du bouton « + » : fond voilé et entrées déployées en arc.
class RadialCreateMenu extends StatelessWidget {
  const RadialCreateMenu({
    super.key,
    required this.animation,
    required this.items,
    required this.center,
    required this.onSelected,
    required this.onDismiss,
  });

  final Animation<double> animation;
  final List<CreateMenuItem> items;

  /// Centre du bouton « + » dans l'écran.
  final Offset center;
  final ValueChanged<CreateMenuItem> onSelected;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final radius = RadialLayout.radiusFor(MediaQuery.sizeOf(context).width, items.length);
    final offsets = RadialLayout.offsets(items.length, radius: radius);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = animation.value;
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: onDismiss,
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 6 * t, sigmaY: 6 * t),
                  child: ColoredBox(color: Colors.black.withValues(alpha: 0.45 * t)),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: center.dy - radius - RadialLayout.lift - 110,
              child: Opacity(
                opacity: Curves.easeOut.transform(t),
                child: Text(
                  'Que voulez-vous créer ?',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.h3.copyWith(color: Colors.white),
                ),
              ),
            ),
            for (final (index, item) in items.indexed) _positioned(item, offsets[index], index, items.length),
          ],
        );
      },
    );
  }

  Widget _positioned(CreateMenuItem item, Offset target, int index, int count) {
    final progress = RadialLayout.intervalOf(index, count).transform(animation.value);
    final eased = Curves.easeOutBack.transform(progress);
    final offset = Offset.lerp(Offset.zero, target, eased)!;
    const half = RadialMenuButton.diameter / 2;
    return Positioned(
      left: center.dx + offset.dx - RadialMenuButton.width / 2,
      top: center.dy + offset.dy - half,
      child: Opacity(
        opacity: progress.clamp(0.0, 1.0),
        child: Transform.scale(
          scale: 0.4 + 0.6 * eased,
          alignment: Alignment.topCenter,
          child: RadialMenuButton(item: item, onTap: () => onSelected(item)),
        ),
      ),
    );
  }
}
