import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/features/events/presentation/controllers/event_providers.dart';
import 'package:beninconnect/shared/widgets/event_tile.dart';
import 'package:beninconnect/shared/widgets/section_title.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Prochains événements en rangée horizontale (masqués s'il n'y en a pas).
class HomeUpcomingEvents extends ConsumerWidget {
  const HomeUpcomingEvents({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(upcomingEventsProvider).value ?? const [];
    if (events.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: 'Événements à venir',
          actionLabel: 'Voir tout',
          onAction: () => context.push(AppRoutes.events),
        ),
        SizedBox(
          height: 186,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [for (final event in events) EventTile(key: ValueKey(event.id), event: event)],
          ),
        ),
      ],
    );
  }
}
