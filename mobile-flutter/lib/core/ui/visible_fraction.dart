import 'package:flutter/widgets.dart';

/// Part visible (0 à 1) d'un widget dans la zone qui défile autour de lui, ou à l'écran.
abstract final class VisibleFraction {
  static double of(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return 0;
    final size = box.size;
    if (size.isEmpty) return 0;
    final rect = box.localToGlobal(Offset.zero) & size;
    final area = _viewport(context) ?? (Offset.zero & MediaQuery.sizeOf(context));
    final visible = rect.intersect(area);
    if (visible.width <= 0 || visible.height <= 0) return 0;
    return (visible.width * visible.height) / (size.width * size.height);
  }

  static Rect? _viewport(BuildContext context) {
    final scrollable = Scrollable.maybeOf(context);
    final box = scrollable?.context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }
}
