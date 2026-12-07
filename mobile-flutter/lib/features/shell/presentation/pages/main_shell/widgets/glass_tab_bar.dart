import 'package:beninconnect/core/theme/app_shadows.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/ui/layout_metrics.dart';
import 'package:beninconnect/features/shell/presentation/pages/main_shell/logic/shell_tab.dart';
import 'package:beninconnect/features/shell/presentation/pages/main_shell/widgets/create_tab_button.dart';
import 'package:beninconnect/features/shell/presentation/pages/main_shell/widgets/glass_tab_item.dart';
import 'package:beninconnect/shared/widgets/glass_surface.dart';
import 'package:flutter/material.dart';

/// Barre d'onglets flottante en verre, bouton central de création.
class GlassTabBar extends StatelessWidget {
  const GlassTabBar({
    super.key,
    required this.currentIndex,
    required this.onSelect,
    required this.onCreate,
    required this.menuProgress,
    this.unreadMessages = 0,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onCreate;
  final Animation<double> menuProgress;
  final int unreadMessages;

  Widget _item(ShellTab tab) => GlassTabItem(
        tab: tab,
        selected: tab.branchIndex == currentIndex,
        badge: tab.label == 'Messages' ? unreadMessages : 0,
        onTap: () => onSelect(tab.branchIndex),
      );

  @override
  Widget build(BuildContext context) {
    const radius = LayoutMetrics.tabBarHeight / 2;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            boxShadow: AppShadows.depth(context.colors, 3),
          ),
          child: GlassSurface(
            borderRadius: radius,
            child: SizedBox(
              height: LayoutMetrics.tabBarHeight,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  children: [
                    ...ShellTab.leading.map(_item),
                    CreateTabButton(onTap: onCreate, menuProgress: menuProgress),
                    ...ShellTab.trailing.map(_item),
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
