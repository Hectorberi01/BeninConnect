import 'package:beninconnect/core/theme/app_shadows.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/pressable_scale.dart';
import 'package:beninconnect/shared/widgets/top_highlight.dart';
import 'package:flutter/material.dart';

/// Bouton central « + » en relief (menu de création).
class CreateTabButton extends StatelessWidget {
  const CreateTabButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      width: 78,
      child: Center(
        child: PressableScale(
          onTap: onTap,
          pressedScale: 0.94,
          semanticLabel: 'Créer',
          child: Container(
            width: 66,
            height: 66,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.glassStrong,
              border: Border.all(color: colors.glassBorder),
              boxShadow: AppShadows.glow(colors.primaryGlow, 18),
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
              child: const ClipOval(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    TopHighlight(),
                    Icon(Icons.add, size: 30, color: Colors.white),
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
