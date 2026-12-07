import 'package:beninconnect/features/preferences/domain/entities/notification_preferences.dart';
import 'package:beninconnect/shared/widgets/switch_row.dart';
import 'package:flutter/material.dart';

/// Catégories de notifications.
class NotificationsSection extends StatelessWidget {
  const NotificationsSection({super.key, required this.value, required this.onChanged});

  final NotificationPreferences value;
  final ValueChanged<NotificationPreferences> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SwitchRow(
          icon: Icons.favorite_border,
          label: 'Activité sociale',
          value: value.social,
          onChanged: (v) => onChanged(value.copyWith(social: v)),
        ),
        SwitchRow(
          icon: Icons.groups_outlined,
          label: 'Communautés',
          value: value.communities,
          onChanged: (v) => onChanged(value.copyWith(communities: v)),
        ),
        SwitchRow(
          icon: Icons.chat_bubble_outline,
          label: 'Messages',
          value: value.messages,
          onChanged: (v) => onChanged(value.copyWith(messages: v)),
        ),
        SwitchRow(
          icon: Icons.event_outlined,
          label: 'Événements',
          value: value.events,
          onChanged: (v) => onChanged(value.copyWith(events: v)),
        ),
      ],
    );
  }
}
