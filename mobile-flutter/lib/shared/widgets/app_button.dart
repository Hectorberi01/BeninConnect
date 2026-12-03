import 'package:beninconnect/core/theme/app_colors.dart';
import 'package:beninconnect/core/theme/app_radius.dart';
import 'package:beninconnect/core/theme/app_shadows.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/pressable_scale.dart';
import 'package:beninconnect/shared/widgets/top_highlight.dart';
import 'package:flutter/material.dart';

enum AppButtonKind { primary, secondary, outline, ghost, danger }

/// Bouton de l'application : dégradé en relief (principal) ou verre bordé.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.kind = AppButtonKind.primary,
    this.icon,
    this.loading = false,
    this.small = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonKind kind;
  final IconData? icon;
  final bool loading;
  final bool small;

  bool get _disabled => onPressed == null || loading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = _foreground(colors);
    final radius = BorderRadius.circular(small ? AppRadius.pill : AppRadius.control);
    final isPrimary = kind == AppButtonKind.primary;

    return Opacity(
      opacity: _disabled ? 0.55 : 1,
      child: PressableScale(
        onTap: _disabled ? null : onPressed,
        semanticLabel: label,
        child: Container(
          constraints: BoxConstraints(minHeight: small ? 36 : 50),
          padding: EdgeInsets.symmetric(horizontal: small ? 14 : 18),
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: isPrimary
                ? LinearGradient(
                    begin: const Alignment(-0.6, -1),
                    end: const Alignment(0.6, 1),
                    colors: [colors.primaryTop, colors.primary, colors.primaryDark],
                  )
                : null,
            color: isPrimary ? null : _background(colors),
            border: _border(colors),
            boxShadow: isPrimary
                ? AppShadows.glow(colors.primaryGlow, 12)
                : kind == AppButtonKind.ghost
                    ? null
                    : AppShadows.depth(colors),
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (kind != AppButtonKind.ghost) const TopHighlight(),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (loading)
                      SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
                      )
                    else if (icon != null)
                      Icon(icon, size: small ? 16 : 20, color: foreground),
                    if (loading || icon != null) const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: (small ? AppTextStyles.label : AppTextStyles.button)
                            .copyWith(color: foreground),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _foreground(AppColors c) => switch (kind) {
        AppButtonKind.primary => c.onPrimary,
        AppButtonKind.danger => c.error,
        AppButtonKind.secondary => c.primaryDark,
        AppButtonKind.outline || AppButtonKind.ghost => c.primary,
      };

  Color _background(AppColors c) => switch (kind) {
        AppButtonKind.secondary => c.primaryLight,
        AppButtonKind.ghost => Colors.transparent,
        _ => c.glassStrong,
      };

  Border? _border(AppColors c) => switch (kind) {
        AppButtonKind.ghost || AppButtonKind.primary => null,
        AppButtonKind.outline => Border.all(color: c.primary, width: 1.2),
        AppButtonKind.danger => Border.all(color: c.error, width: 1.2),
        AppButtonKind.secondary => Border.all(color: c.glassBorder, width: 1.2),
      };
}
