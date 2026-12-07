import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/core/ui/layout_metrics.dart';
import 'package:beninconnect/features/messages/presentation/controllers/conversations_controller.dart';
import 'package:beninconnect/features/notifications/presentation/controllers/app_badge_controller.dart';
import 'package:beninconnect/features/notifications/presentation/controllers/notification_navigation.dart';
import 'package:beninconnect/features/notifications/presentation/controllers/push_controller.dart';
import 'package:beninconnect/features/shell/presentation/pages/main_shell/logic/create_menu_item.dart';
import 'package:beninconnect/features/shell/presentation/pages/main_shell/widgets/glass_tab_bar.dart';
import 'package:beninconnect/features/shell/presentation/pages/main_shell/widgets/radial_create_menu.dart';
import 'package:beninconnect/features/voyages/presentation/controllers/voyages_enabled_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Zone connectée : onglets (état conservé), barre flottante et menu radial « Créer ».
class MainShellPage extends ConsumerStatefulWidget {
  const MainShellPage({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends ConsumerState<MainShellPage> with SingleTickerProviderStateMixin {
  late final _menu = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
    reverseDuration: const Duration(milliseconds: 220),
  );

  @override
  void initState() {
    super.initState();
    // Statut lu dès l'arrivée dans l'app : le menu est complet à la première ouverture.
    ref.read(voyagesEnabledProvider);
    // Push touchée avant l'affichage de la zone connectée (app lancée par la notification).
    WidgetsBinding.instance.addPostFrameCallback((_) => _openFromPush(ref.read(notificationNavigationProvider)));
    // Reconstruit seulement aux changements d'état (ouvert, fermé) ; l'animation se redessine seule.
    _menu.addStatusListener((_) => setState(() {}));
  }

  bool get _menuOpen => _menu.status == AnimationStatus.forward || _menu.status == AnimationStatus.completed;

  @override
  void dispose() {
    _menu.dispose();
    super.dispose();
  }

  void _toggleMenu() {
    HapticFeedback.lightImpact();
    _menuOpen ? _menu.reverse() : _menu.forward();
  }

  void _openFromPush(String? route) {
    if (route == null || !mounted) return;
    ref.read(notificationNavigationProvider.notifier).consumed();
    context.push(route);
  }

  Future<void> _onSelected(CreateMenuItem item) async {
    HapticFeedback.selectionClick();
    await _menu.reverse();
    if (!mounted) return;
    final route = item.route;
    route == null ? AppToast.comingSoon() : context.push(route);
  }

  void _select(int index) {
    if (_menuOpen) _menu.reverse();
    widget.shell.goBranch(index, initialLocation: index == widget.shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..watch(pushControllerProvider)
      ..watch(appBadgeControllerProvider)
      ..listen(notificationNavigationProvider, (_, route) => _openFromPush(route));
    final size = MediaQuery.sizeOf(context);
    final bottomGap = LayoutMetrics.tabBarBottomGap(context);
    // Le « + » est au milieu de la barre, elle-même centrée.
    final createCenter = Offset(size.width / 2, size.height - bottomGap - LayoutMetrics.tabBarHeight / 2);

    return PopScope(
      // Retour Android : ferme d'abord le menu.
      canPop: _menu.isDismissed,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _menu.reverse();
      },
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(child: widget.shell),
            if (!_menu.isDismissed)
              Positioned.fill(
                child: RadialCreateMenu(
                  animation: _menu,
                  items: CreateMenuItem.available(
                    voyagesEnabled: ref.watch(voyagesEnabledProvider).value ?? false,
                  ),
                  center: createCenter,
                  onSelected: _onSelected,
                  onDismiss: _menu.reverse,
                ),
              ),
            Positioned(
              left: 14,
              right: 14,
              bottom: bottomGap,
              child: GlassTabBar(
                currentIndex: widget.shell.currentIndex,
                onSelect: _select,
                onCreate: _toggleMenu,
                menuProgress: _menu,
                unreadMessages: ref.watch(unreadMessagesProvider),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
