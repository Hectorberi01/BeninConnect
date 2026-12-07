import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/events/domain/entities/community_event.dart';
import 'package:beninconnect/features/events/domain/rules/event_texts.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:beninconnect/shared/widgets/app_tag.dart';
import 'package:beninconnect/shared/widgets/event_date_badge.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/participation_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Carte pleine largeur d'un événement, avec inscription.
class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.event});

  final CommunityEvent event;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => context.push(AppRoutes.event(event.id)),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 130,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppImage(path: event.imagePath),
                Positioned(top: 10, left: 10, child: EventDateBadge(date: event.startsAt)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppTag(label: event.category),
                const SizedBox(height: 6),
                Text(
                  event.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.h3.copyWith(color: context.colors.text),
                ),
                const SizedBox(height: 4),
                MutedText(
                  '${DateFormatter.capitalized(DateFormatter.longDate(event.startsAt))} · '
                  '${DateFormatter.clock(event.startsAt)}',
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: MutedText('${event.city} · ${EventTexts.participants(event)}', maxLines: 1)),
                    const SizedBox(width: 10),
                    ParticipationButton(event: event, small: true),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
