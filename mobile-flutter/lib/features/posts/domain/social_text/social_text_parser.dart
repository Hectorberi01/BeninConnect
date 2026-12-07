import 'package:beninconnect/features/posts/domain/social_text/social_text_part.dart';

/// Membre mentionnable : identifiant et « Prénom Nom ».
typedef MentionTarget = ({String id, String displayName});

/// Découpe un texte en morceaux (mêmes règles que le serveur, SocialText).
abstract final class SocialTextParser {
  static final _wordChar = RegExp(r'[\p{L}\p{N}_]', unicode: true);
  static final _tag = RegExp(r'^#([\p{L}\p{N}_]{2,40})', unicode: true);
  static final _link = RegExp(r'^https?://[^\s<>"]+', caseSensitive: false);
  static final _linkTrailing = RegExp(r'[.,;:!?)\]»"' "'" r'…]+$');

  /// Hashtag comparable : sans #, en minuscules.
  static String normalizeTag(String tag) => tag.trim().replaceFirst(RegExp(r'^#+'), '').toLowerCase();

  static List<SocialTextPart> parse(String text, {List<MentionTarget> mentioned = const []}) {
    final labels = [for (final m in mentioned) (id: m.id, label: '@${m.displayName}')]
      ..sort((a, b) => b.label.length.compareTo(a.label.length));
    final parts = <SocialTextPart>[];
    final buffer = StringBuffer();
    void flush() {
      if (buffer.isNotEmpty) parts.add(PlainPart(buffer.toString()));
      buffer.clear();
    }

    var i = 0;
    while (i < text.length) {
      final char = text[i];
      final boundary = i == 0 || !_wordChar.hasMatch(text[i - 1]);
      if (boundary && char == '@') {
        final hit = labels.where((l) => text.startsWith(l.label, i)).firstOrNull;
        if (hit != null) {
          flush();
          parts.add(MentionPart(hit.label, userId: hit.id));
          i += hit.label.length;
          continue;
        }
      }
      if (boundary && (char == 'h' || char == 'H')) {
        final match = _link.firstMatch(text.substring(i));
        if (match != null) {
          final url = match.group(0)!.replaceFirst(_linkTrailing, '');
          flush();
          parts.add(LinkPart(url, url: url));
          i += url.length;
          continue;
        }
      }
      if (boundary && char == '#') {
        final match = _tag.firstMatch(text.substring(i));
        if (match != null) {
          flush();
          parts.add(TagPart(match.group(0)!, tag: normalizeTag(match.group(1)!)));
          i += match.group(0)!.length;
          continue;
        }
      }
      buffer.write(char);
      i++;
    }
    flush();
    return parts;
  }
}
