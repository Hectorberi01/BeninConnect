import 'package:beninconnect/features/events/domain/entities/community_event.dart';
import 'package:beninconnect/features/events/presentation/controllers/event_updates_controller.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/event_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Événements de la communauté ; les membres peuvent en créer.
class CommunityEventsSection extends ConsumerWidget {
  const CommunityEventsSection({super.key, required this.events, required this.canCreate, required this.onCreate});

  final List<CommunityEvent> events;
  final bool canCreate;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shown = EventUpdatesController.apply(events, ref.watch(eventUpdatesControllerProvider));
    return Column(
      children: [
        if (canCreate)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: AppButton(
              label: 'Créer un événement',
              icon: Icons.edit_calendar_outlined,
              kind: AppButtonKind.secondary,
              onPressed: onCreate,
            ),
          ),
        if (shown.isEmpty)
          const EmptyStateView(icon: Icons.event_busy_outlined, title: 'Aucun événement prévu')
        else
          for (final event in shown) EventCard(key: ValueKey(event.id), event: event),
      ],
    );
  }
}
