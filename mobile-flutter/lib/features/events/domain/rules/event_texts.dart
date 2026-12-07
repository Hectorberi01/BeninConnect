import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/events/domain/entities/community_event.dart';

/// Textes d'un événement (cartes, détail, partage).
abstract final class EventTexts {
  /// « 12 / 30 participants » ou « 12 participants ».
  static String participants(CommunityEvent e) => e.capacity != null
      ? '${e.participantCount} / ${e.capacity} participants'
      : DateFormatter.plural(e.participantCount, 'participant');

  /// Même jour : « Mardi 3 décembre 2026 · 18:00 – 20:00 » ; sinon « Du 3 décembre au 5 décembre · 18:00 ».
  static String schedule(CommunityEvent e) {
    final start = e.startsAt.toLocal();
    final end = e.endsAt.toLocal();
    final sameDay = start.year == end.year && start.month == end.month && start.day == end.day;
    if (sameDay) {
      return '${DateFormatter.capitalized(DateFormatter.longDate(start))} · '
          '${DateFormatter.clock(start)} – ${DateFormatter.clock(end)}';
    }
    return 'Du ${DateFormatter.dayMonth(start)} au ${DateFormatter.dayMonth(end)} · ${DateFormatter.clock(start)}';
  }

  static String shareMessage(CommunityEvent e, String link) =>
      '« ${e.title} » sur BéninConnect\n📅 ${schedule(e)}\n📍 ${e.location}\n\n$link';
}
