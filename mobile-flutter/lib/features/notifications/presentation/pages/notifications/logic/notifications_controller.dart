import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/notifications/di/notifications_providers.dart';
import 'package:beninconnect/features/notifications/domain/entities/app_notification.dart';
import 'package:beninconnect/features/notifications/domain/entities/notification_category.dart';
import 'package:beninconnect/features/notifications/presentation/controllers/notifications_signal.dart';
import 'package:beninconnect/features/notifications/presentation/controllers/unread_notifications_controller.dart';
import 'package:beninconnect/features/notifications/presentation/pages/notifications/logic/notifications_state.dart';
import 'package:beninconnect/shared/models/action_outcome.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationsControllerProvider =
    NotifierProvider.autoDispose<NotificationsController, NotificationsState>(NotificationsController.new);

/// Écran Notifications : filtre, lecture, suppression.
/// Rechargé à chaque push reçu et au retour dans l'app.
class NotificationsController extends Notifier<NotificationsState> {
  @override
  NotificationsState build() {
    ref.listen(notificationsSignalProvider, (_, _) => load());
    final lifecycle = AppLifecycleListener(onResume: load);
    ref.onDispose(lifecycle.dispose);
    Future.microtask(load);
    return const NotificationsState();
  }

  UnreadNotificationsController get _unread => ref.read(unreadNotificationsControllerProvider.notifier);

  /// Renvoie un message si le rechargement échoue alors que la liste est affichée.
  Future<String?> load() async {
    final category = state.category;
    try {
      final items = await ref.read(getNotificationsProvider)(category: category);
      if (ref.mounted && state.category == category) {
        state = state.copyWith(status: LoadStatus.ready, items: items);
      }
      return null;
    } catch (error) {
      final message = AppException.messageOf(error);
      if (!ref.mounted) return null;
      if (state.status != LoadStatus.ready) {
        state = state.copyWith(status: LoadStatus.failure, errorMessage: message);
        return null;
      }
      return message;
    }
  }

  void selectCategory(NotificationCategory? category) {
    if (category == state.category) return;
    state = state.copyWith(category: () => category, status: LoadStatus.loading, items: const []);
    load();
  }

  /// Marquée lue avant d'ouvrir sa cible.
  Future<void> markRead(AppNotification notification) async {
    if (notification.isRead) return;
    state = state.copyWith(items: [for (final n in state.items) n.id == notification.id ? n.copyWith(isRead: true) : n]);
    _unread.set(ref.read(unreadNotificationsControllerProvider) - 1);
    try {
      await ref.read(markNotificationReadProvider)(notification.id);
    } catch (_) {
      await _unread.refresh();
    }
  }

  Future<ActionOutcome> markAllRead() async {
    try {
      await ref.read(markAllNotificationsReadProvider)();
      if (ref.mounted) state = state.copyWith(items: [for (final n in state.items) n.copyWith(isRead: true)]);
      _unread.set(0);
      return const ActionOutcome.success('Toutes les notifications sont lues.');
    } catch (error) {
      return ActionOutcome.failure(AppException.messageOf(error));
    }
  }

  /// Retirée tout de suite de la liste ; renvoie le message d'erreur éventuel.
  Future<String?> remove(AppNotification notification) async {
    final previous = state.items;
    state = state.copyWith(items: [for (final n in previous) if (n.id != notification.id) n]);
    try {
      await ref.read(deleteNotificationProvider)(notification.id);
      if (!notification.isRead) await _unread.refresh();
      return null;
    } catch (error) {
      if (ref.mounted) state = state.copyWith(items: previous);
      return AppException.messageOf(error);
    }
  }

  Future<ActionOutcome> clear() async {
    try {
      final count = await ref.read(clearNotificationsProvider)(category: state.category);
      if (ref.mounted) state = state.copyWith(items: const []);
      await _unread.refresh();
      return ActionOutcome.success(
        count > 0
            ? '${DateFormatter.plural(count, 'notification')} supprimée${count > 1 ? 's' : ''}.'
            : 'Aucune notification à supprimer.',
      );
    } catch (error) {
      return ActionOutcome.failure(AppException.messageOf(error));
    }
  }
}
