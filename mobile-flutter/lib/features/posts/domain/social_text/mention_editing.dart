import 'package:beninconnect/features/posts/domain/social_text/social_text_parser.dart';

/// Mention en cours de saisie : « @Ko » juste avant le curseur.
class MentionQuery {
  const MentionQuery({required this.query, required this.start});

  final String query;

  /// Position du @.
  final int start;
}

/// Saisie des @mentions dans un champ de texte.
abstract final class MentionEditing {
  static final _pending = RegExp(r'(?:^|[^\p{L}\p{N}_])@([\p{L}\p{N}_-]{0,30})$', unicode: true);

  static MentionQuery? queryAt(String text, int cursor) {
    final end = cursor.clamp(0, text.length);
    final match = _pending.firstMatch(text.substring(0, end));
    if (match == null) return null;
    final query = match.group(1)!;
    return MentionQuery(query: query, start: end - query.length - 1);
  }

  /// Remplace la mention en cours par « @Prénom Nom ».
  static ({String text, int cursor}) insert(String text, int cursor, MentionTarget member) {
    final pending = queryAt(text, cursor);
    if (pending == null) return (text: text, cursor: cursor);
    final label = '@${member.displayName} ';
    return (
      text: text.substring(0, pending.start) + label + text.substring(cursor.clamp(0, text.length)),
      cursor: pending.start + label.length,
    );
  }

  /// Membres choisis dont la mention figure encore dans le texte.
  static List<String> keptIds(String text, List<MentionTarget> chosen) => {
        for (final m in chosen)
          if (text.contains('@${m.displayName}')) m.id,
      }.toList();
}
