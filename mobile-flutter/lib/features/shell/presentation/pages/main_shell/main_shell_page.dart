import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/core/ui/layout_metrics.dart';
import 'package:beninconnect/features/shell/presentation/pages/main_shell/widgets/glass_tab_bar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Zone connectée : onglets (état conservé) et barre flottante.
class MainShellPage extends StatelessWidget {
  const MainShellPage({super.key, required this.shell});

  final StatefulNavigationShell shell;

  void _select(int index) =>
      shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: shell),
          Positioned(
            left: 14,
            right: 14,
            bottom: LayoutMetrics.tabBarBottomGap(context),
            child: GlassTabBar(
              currentIndex: shell.currentIndex,
              onSelect: _select,
              onCreate: AppToast.comingSoon,
            ),
          ),
        ],
      ),
    );
  }
}
