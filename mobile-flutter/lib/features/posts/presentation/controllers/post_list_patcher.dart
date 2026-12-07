import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_events.dart';

/// Applique un événement à une liste de publications affichée.
abstract final class PostListPatcher {
  static List<Post> apply(List<Post> posts, PostEvent event) => switch (event) {
        PostChanged(:final post) => [for (final p in posts) p.id == post.id ? post : p],
        // Chaque liste décide si la nouvelle publication la concerne (insertAtTop).
        PostCreated() => posts,
        PostRemoved(:final postId) => posts.where((p) => p.id != postId).toList(),
        AuthorHidden(:final userId) => posts.where((p) => p.authorId != userId).toList(),
      };

  /// Ajoute une nouvelle publication en tête (sans doublon).
  static List<Post> insertAtTop(List<Post> posts, Post post) =>
      posts.any((p) => p.id == post.id) ? posts : [post, ...posts];
}
