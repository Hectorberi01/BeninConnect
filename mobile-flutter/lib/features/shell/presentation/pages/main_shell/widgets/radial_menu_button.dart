import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/features/shell/presentation/pages/main_shell/logic/create_menu_item.dart';
import 'package:beninconnect/shared/widgets/pressable_scale.dart';
import 'package:beninconnect/shared/widgets/top_highlight.dart';
import 'package:flutter/material.dart';

/// Entrée du menu radial : pastille colorée et libellé.
class RadialMenuButton extends StatelessWidget {
  const RadialMenuButton({super.key, required this.item, required this.onTap});

  static const diameter = 58.0;

  /// Largeur réservée au libellé sous la pastille.
  static const width = 88.0;

  final CreateMenuItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = item.accent;
    return SizedBox(
      width: width,
      child: PressableScale(
        onTap: onTap,
        pressedScale: 0.9,
        semanticLabel: '${item.title}. ${item.description}',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: diameter,
              height: diameter,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color.lerp(accent, Colors.white, 0.25)!, accent],
                ),
                border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 2),
              ),
              child: ClipOval(
                child: Stack(
                  alignment: Alignment.center,
                  children: [const TopHighlight(), Icon(item.icon, size: 26, color: Colors.white)],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.label.copyWith(color: Colors.white, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
