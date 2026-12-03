import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/shell/presentation/pages/main_shell/logic/shell_tab.dart';
import 'package:beninconnect/shared/widgets/app_badge.dart';
import 'package:flutter/material.dart';

/// Onglet de la barre flottante.
class GlassTabItem extends StatelessWidget {
  const GlassTabItem({
    super.key,
    required this.tab,
    required this.selected,
    required this.onTap,
    this.badge = 0,
  });

  final ShellTab tab;
  final bool selected;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = selected ? colors.primary : colors.textSecondary;
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        label: tab.label,
        child: InkResponse(
          onTap: onTap,
          radius: 36,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(selected ? tab.activeIcon : tab.icon, size: 25, color: color),
                  if (badge > 0) Positioned(top: -5, right: -11, child: AppBadge(count: badge)),
                ],
              ),
              const SizedBox(height: 3),
              FittedBox(
                child: Text(
                  tab.label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: color,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
