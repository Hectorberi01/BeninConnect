import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/events/domain/entities/community_event.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:beninconnect/shared/widgets/event_date_badge.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Vignette d'un événement (rangée horizontale).
class EventTile extends StatelessWidget {
  const EventTile({super.key, required this.event});

  final CommunityEvent event;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: AppCard(
        onTap: () => context.push(AppRoutes.event(event.id)),
        margin: const EdgeInsets.only(right: 12, bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 96,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppImage(path: event.imagePath),
                  Positioned(top: 8, left: 8, child: EventDateBadge(date: event.startsAt)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.label.copyWith(fontSize: 14, color: context.colors.text),
                  ),
                  const SizedBox(height: 4),
                  MutedText(
                    '${DateFormatter.shortDate(event.startsAt)} · ${DateFormatter.clock(event.startsAt)} · ${event.city}',
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
