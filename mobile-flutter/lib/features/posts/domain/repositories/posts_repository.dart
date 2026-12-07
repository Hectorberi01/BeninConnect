import 'package:beninconnect/features/posts/domain/entities/comment.dart';
import 'package:beninconnect/features/posts/domain/entities/new_comment.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/domain/entities/post_draft.dart';

abstract interface class PostsRepository {
  Future<Post> getPost(String id);

  Future<Post> createPost(PostDraft draft);

  /// Réservé à l'auteur ; la communauté ne change pas.
  Future<Post> updatePost(String postId, PostDraft draft);

  Future<List<Post>> getCommunityPosts(String communityId);

  /// Hashtag sans #, en minuscules.
  /// Publications dont le texte contient la recherche.
  Future<List<Post>> searchPosts(String query);

  Future<List<Post>> getTagPosts(String tag);

  Future<Post> toggleLike(String postId);

  /// Vrai si la publication est maintenant enregistrée.
  Future<bool> toggleSave(String postId);

  Future<Set<String>> getSavedPostIds();

  /// Publications d'un membre (celles que je peux voir).
  Future<List<Post>> getAuthorPosts(String authorId);

  Future<List<Post>> getSavedPosts();

  /// Épingle sur le profil (3 au plus) ; réservé à l'auteur.
  Future<Post> setPinned(String postId, {required bool pinned});

  Future<void> delete(String postId);

  /// Compte un partage hors de l'application.
  Future<Post> recordShare(String postId);

  Future<List<Comment>> getComments(String postId);

  Future<Comment> addComment(String postId, NewComment comment);

  /// Même emoji : retire ; autre : remplace.
  Future<Comment> reactToComment(String postId, String commentId, String emoji);

  /// commentId null : retire l'épingle.
  Future<Post> pinComment(String postId, String? commentId);
}
