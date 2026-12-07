import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/events/di/events_providers.dart';
import 'package:beninconnect/features/events/domain/entities/community_event.dart';
import 'package:beninconnect/shared/models/action_outcome.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final eventUpdatesControllerProvider =
    NotifierProvider<EventUpdatesController, Map<String, CommunityEvent>>(EventUpdatesController.new);

/// Dernière version connue des événements modifiés (participation) : toutes les listes l'affichent.
class EventUpdatesController extends Notifier<Map<String, CommunityEvent>> {
  final _busy = <String>{};

  @override
  Map<String, CommunityEvent> build() => const {};

  /// Version à jour de chaque événement de la liste.
  static List<CommunityEvent> apply(List<CommunityEvent> events, Map<String, CommunityEvent> updates) =>
      [for (final e in events) updates[e.id] ?? e];

  bool isBusy(String eventId) => _busy.contains(eventId);

  /// Inscrit ou désinscrit ; null si déjà en cours.
  Future<ActionOutcome?> toggle(CommunityEvent event) async {
    if (!_busy.add(event.id)) return null;
    state = {...state};
    try {
      final result = await ref.read(toggleParticipationProvider)(event.id);
      state = {...state, event.id: result.event};
      return ActionOutcome.success(
        result.isParticipating ? 'Vous participez à « ${event.title} ».' : 'Participation annulée.',
      );
    } catch (error) {
      return ActionOutcome.failure(AppException.messageOf(error));
    } finally {
      _busy.remove(event.id);
      if (ref.mounted) state = {...state};
    }
  }
}
