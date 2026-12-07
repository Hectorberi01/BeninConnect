/// Réaction d'un membre (commentaire, message). Une seule par membre.
class Reaction {
  const Reaction({required this.userId, required this.emoji});

  final String userId;
  final String emoji;
}

/// Réactions regroupées par emoji.
class ReactionGroup {
  const ReactionGroup({required this.emoji, required this.count, required this.mine});

  final String emoji;
  final int count;
  final bool mine;
}

abstract final class Reactions {
  /// Réactions proposées (mêmes valeurs que l'API).
  static const available = ['❤️', '👍', '😂', '😮', '😢', '🙏'];

  static const heart = '❤️';

  /// Groupes dans l'ordre d'apparition.
  static List<ReactionGroup> group(List<Reaction> reactions, String me) {
    final order = <String>[];
    final counts = <String, int>{};
    final mine = <String>{};
    for (final r in reactions) {
      if (!counts.containsKey(r.emoji)) order.add(r.emoji);
      counts[r.emoji] = (counts[r.emoji] ?? 0) + 1;
      if (r.userId == me) mine.add(r.emoji);
    }
    return [
      for (final emoji in order) ReactionGroup(emoji: emoji, count: counts[emoji]!, mine: mine.contains(emoji)),
    ];
  }

  static String? mineOf(List<Reaction> reactions, String me) {
    for (final r in reactions) {
      if (r.userId == me) return r.emoji;
    }
    return null;
  }

  /// Même emoji : retire ; autre : remplace ; sinon ajoute.
  static List<Reaction> toggle(List<Reaction> reactions, String userId, String emoji) {
    final current = mineOf(reactions, userId);
    final others = reactions.where((r) => r.userId != userId).toList();
    return current == emoji ? others : [...others, Reaction(userId: userId, emoji: emoji)];
  }
}
