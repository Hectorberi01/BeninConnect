import 'package:beninconnect/shared/models/reaction.dart';

/// Conversion JSON des réactions (commentaires, messages).
abstract final class ReactionModel {
  static List<Reaction> listFromJson(Object? json) => (json as List<Object?>? ?? const [])
      .cast<Map<String, Object?>>()
      .map((r) => Reaction(userId: r['userId'] as String, emoji: r['emoji'] as String))
      .toList();
}
