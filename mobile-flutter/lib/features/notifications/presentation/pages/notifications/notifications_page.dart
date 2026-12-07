import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/core/ui/confirm_dialog.dart';
import 'package:beninconnect/features/notifications/domain/entities/app_notification.dart';
import 'package:beninconnect/features/notifications/domain/entities/notification_category.dart';
import 'package:beninconnect/features/notifications/domain/rules/notification_route.dart';
import 'package:beninconnect/features/notifications/presentation/controllers/unread_notifications_controller.dart';
import 'package:beninconnect/features/notifications/presentation/pages/notifications/logic/notifications_controller.dart';
import 'package:beninconnect/features/notifications/presentation/pages/notifications/widgets/notification_tile.dart';
import 'package:beninconnect/shared/models/action_outcome.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/filter_chip_row.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Notifications : catégories, tout lire, effacer, ouverture de la cible.
class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  static final _categories = [
    const FilterChipOption<NotificationCategory>(value: null, label: 'Toutes'),
    for (final c in NotificationCategory.values) FilterChipOption(value: c, label: c.label),
  ];

  void _announce(ActionOutcome outcome) =>
      AppToast.show(outcome.message, kind: outcome.isSuccess ? ToastKind.info : ToastKind.error);

  Future<void> _open(BuildContext context, WidgetRef ref, AppNotification n) async {
    await ref.read(notificationsControllerProvider.notifier).markRead(n);
    if (!context.mounted) return;
    final route = NotificationRoute.of(n.target, n.targetId);
    route == null ? AppToast.show(n.body) : context.push(route);
  }

  Future<void> _clear(BuildContext context, WidgetRef ref, NotificationCategory? category) async {
    final scope = category == null ? 'toutes vos notifications' : 'les notifications « ${category.label.toLowerCase()} »';
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Tout effacer ?',
      message: 'Supprimer $scope ? Cette action est définitive.',
      confirmLabel: 'Tout effacer',
      destructive: true,
    );
    if (confirmed) _announce(await ref.read(notificationsControllerProvider.notifier).clear());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationsControllerProvider);
    final controller = ref.read(notificationsControllerProvider.notifier);
    final unread = ref.watch(unreadNotificationsControllerProvider);
    final colors = context.colors;

    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            ScreenHeader(
              title: 'Notifications',
              subtitle: unread > 0 ? '$unread non lue${unread > 1 ? 's' : ''}' : 'Tout est lu',
              actions: [
                IconButton(
                  tooltip: 'Tout marquer comme lu',
                  icon: Icon(Icons.done_all, color: unread > 0 ? colors.primary : colors.border),
                  onPressed: unread == 0 ? null : () async => _announce(await controller.markAllRead()),
                ),
                IconButton(
                  tooltip: 'Tout effacer',
                  icon: Icon(Icons.delete_sweep_outlined, color: state.items.isEmpty ? colors.border : colors.text),
                  onPressed: state.items.isEmpty ? null : () => _clear(context, ref, state.category),
                ),
              ],
            ),
            FilterChipRow<NotificationCategory>(
              options: _categories,
              selected: state.category,
              onSelected: controller.selectCategory,
            ),
            Expanded(
              child: switch (state.status) {
                LoadStatus.loading => const LoadingView(label: 'Chargement des notifications…'),
                LoadStatus.failure => Center(
                    child: ErrorStateView(message: state.errorMessage ?? '', onRetry: controller.load),
                  ),
                LoadStatus.ready => RefreshIndicator(
                    onRefresh: () async {
                      final error = await controller.load();
                      if (error != null) AppToast.show(error, kind: ToastKind.error);
                    },
                    child: state.items.isEmpty
                        ? ListView(
                            children: const [
                              EmptyStateView(
                                icon: Icons.notifications_off_outlined,
                                title: 'Aucune notification',
                                message: "Vous serez prévenu ici de l'activité de vos communautés.",
                              ),
                            ],
                          )
                        : ListView(
                            padding: EdgeInsets.only(top: 4, bottom: MediaQuery.paddingOf(context).bottom + 16),
                            children: [
                              for (final n in state.items)
                                NotificationTile(
                                  key: ValueKey(n.id),
                                  notification: n,
                                  onTap: () => _open(context, ref, n),
                                  onDelete: () async {
                                    final error = await controller.remove(n);
                                    if (error != null) AppToast.show(error, kind: ToastKind.error);
                                  },
                                ),
                            ],
                          ),
                  ),
              },
            ),
          ],
        ),
      ),
    );
  }
}
