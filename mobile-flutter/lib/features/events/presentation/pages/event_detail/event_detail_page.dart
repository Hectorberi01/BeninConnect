import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/events/domain/entities/community_event.dart';
import 'package:beninconnect/features/events/domain/rules/event_texts.dart';
import 'package:beninconnect/features/events/presentation/controllers/event_providers.dart';
import 'package:beninconnect/features/events/presentation/controllers/event_share.dart';
import 'package:beninconnect/features/events/presentation/pages/event_detail/logic/event_community_provider.dart';
import 'package:beninconnect/features/events/presentation/pages/event_detail/widgets/event_cover_header.dart';
import 'package:beninconnect/shared/widgets/info_line.dart';
import 'package:beninconnect/features/users/presentation/controllers/user_provider.dart';
import 'package:beninconnect/shared/widgets/app_list_row.dart';
import 'package:beninconnect/shared/widgets/app_tag.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/participation_button.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/user_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Détail d'un événement et inscription.
class EventDetailPage extends ConsumerWidget {
  const EventDetailPage({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final event = ref.watch(eventProvider(eventId));
    return Scaffold(
      body: ScreenBackground(
        child: switch (event) {
          AsyncData(:final value) => _EventDetails(event: value),
          AsyncError(:final error) => Column(
              children: [
                const ScreenHeader(title: 'Événement'),
                Expanded(
                  child: Center(
                    child: ErrorStateView(
                      message: AppException.messageOf(error),
                      onRetry: () => ref.invalidate(eventProvider(eventId)),
                    ),
                  ),
                ),
              ],
            ),
          _ => const Column(children: [ScreenHeader(title: 'Événement'), Expanded(child: LoadingView())]),
        },
      ),
    );
  }
}

class _EventDetails extends ConsumerWidget {
  const _EventDetails({required this.event});

  final CommunityEvent event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final organizer = ref.watch(userProvider(event.organizerId)).value;
    final communityId = event.communityId;
    final community = communityId == null ? null : ref.watch(eventCommunityProvider(communityId)).value;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              EventCoverHeader(
                imagePath: event.imagePath,
                onBack: () => context.canPop() ? context.pop() : context.go(AppRoutes.home),
                onShare: () => EventShare.share(event),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppTag(label: event.category),
                    const SizedBox(height: 8),
                    Text(event.title, style: AppTextStyles.h1.copyWith(color: colors.text)),
                    const SizedBox(height: 12),
                    InfoLine(icon: Icons.schedule, title: EventTexts.schedule(event)),
                    InfoLine(icon: Icons.place_outlined, title: event.address, subtitle: event.location),
                    InfoLine(
                      icon: Icons.groups_outlined,
                      title: EventTexts.participants(event),
                      subtitle: event.capacity != null
                          ? 'Capacité : ${event.capacity} places'
                          : 'Entrée libre, sans limite de places',
                    ),
                    const SizedBox(height: 16),
                    Text('À propos', style: AppTextStyles.h3.copyWith(color: colors.text)),
                    const SizedBox(height: 6),
                    Text(event.description, style: AppTextStyles.body.copyWith(color: colors.text)),
                    const SizedBox(height: 20),
                    Text('Organisateur', style: AppTextStyles.h3.copyWith(color: colors.text)),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              if (organizer != null)
                UserRow(user: organizer, onTap: () => context.push(AppRoutes.user(organizer.id))),
              if (community != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: AppListRow(
                    icon: Icons.groups_outlined,
                    label: 'Organisé dans « ${community.name} »',
                    last: true,
                    onTap: () => context.push(AppRoutes.community(community.id)),
                  ),
                ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.paddingOf(context).bottom + 12),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(top: BorderSide(color: colors.border, width: 0.5)),
          ),
          child: ParticipationButton(event: event),
        ),
      ],
    );
  }
}
