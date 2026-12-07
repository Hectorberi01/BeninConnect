import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/messages/domain/entities/message.dart';

/// Ligne de la discussion : séparateur de jour ou message.
sealed class ChatRow {
  const ChatRow();
}

class DayRow extends ChatRow {
  const DayRow(this.label);
  final String label;
}

class MessageRow extends ChatRow {
  const MessageRow(this.message);
  final Message message;
}

abstract final class ChatRows {
  /// Messages chronologiques précédés d'un séparateur à chaque nouveau jour.
  static List<ChatRow> build(List<Message> messages, {DateTime? now}) {
    final rows = <ChatRow>[];
    DateTime? lastDay;
    for (final m in messages) {
      final local = m.sentAt.toLocal();
      final day = DateTime(local.year, local.month, local.day);
      if (day != lastDay) rows.add(DayRow(DateFormatter.dayLabel(m.sentAt, now: now)));
      lastDay = day;
      rows.add(MessageRow(m));
    }
    return rows;
  }
}
