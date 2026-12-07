import 'package:beninconnect/features/posts/domain/entities/comment.dart';

/// Ligne de la liste des commentaires.
sealed class CommentRow {
  const CommentRow();
}

class CommentEntry extends CommentRow {
  const CommentEntry({required this.comment, required this.isPinned});

  final Comment comment;
  final bool isPinned;
}

/// « Voir les 3 autres réponses » / « Masquer les réponses ».
class RepliesToggle extends CommentRow {
  const RepliesToggle({required this.rootId, required this.count, required this.expanded});

  final String rootId;
  final int count;
  final bool expanded;

  String get label => expanded
      ? 'Masquer les réponses'
      : count == 1
          ? 'Voir 1 autre réponse'
          : 'Voir les $count autres réponses';
}
