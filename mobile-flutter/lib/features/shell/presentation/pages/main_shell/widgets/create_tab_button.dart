import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/pressable_scale.dart';
import 'package:beninconnect/shared/widgets/top_highlight.dart';
import 'package:flutter/material.dart';

/// Bouton central « + » en relief ; pivote en « × » quand le menu est ouvert.
class CreateTabButton extends StatelessWidget {
  const CreateTabButton({super.key, required this.onTap, required this.menuProgress});

  final VoidCallback onTap;

  /// 0 : menu fermé, 1 : ouvert.
  final Animation<double> menuProgress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      width: 78,
      child: Center(
        child: PressableScale(
          onTap: onTap,
          pressedScale: 0.94,
          semanticLabel: menuProgress.value > 0.5 ? 'Fermer le menu Créer' : 'Créer',
          child: Container(
            width: 66,
            height: 66,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.glassStrong,
              border: Border.all(color: colors.glassBorder),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: const Alignment(-0.6, -1),
                  end: const Alignment(0.6, 1),
                  colors: [colors.primaryTop, colors.primary, colors.primaryDark],
                ),
              ),
              child: ClipOval(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const TopHighlight(),
                    RotationTransition(
                      // 1/8 de tour : « + » devient « × ».
                      turns: Tween(begin: 0.0, end: 0.125).animate(
                        CurvedAnimation(parent: menuProgress, curve: Curves.easeOutBack),
                      ),
                      child: const Icon(Icons.add, size: 30, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
