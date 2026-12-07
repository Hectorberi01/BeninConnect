import 'package:beninconnect/features/posts/data/datasources/posts_remote_data_source.dart';
import 'package:beninconnect/features/posts/domain/entities/comment.dart';
import 'package:beninconnect/features/posts/domain/entities/new_comment.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/domain/entities/post_draft.dart';
import 'package:beninconnect/features/posts/domain/repositories/posts_repository.dart';

class PostsRepositoryImpl implements PostsRepository {
  PostsRepositoryImpl(this._remote);

  final PostsRemoteDataSource _remote;

  @override
  Future<Post> getPost(String id) => _remote.getPost(id);

  @override
  Future<Post> createPost(PostDraft draft) => _remote.createPost(draft);

  @override
  Future<Post> updatePost(String postId, PostDraft draft) => _remote.updatePost(postId, draft);

  @override
  Future<List<Post>> getCommunityPosts(String communityId) => _remote.getPosts(communityId: communityId);

  @override
  Future<List<Post>> getTagPosts(String tag) => _remote.getPosts(tag: tag);

  @override
  Future<List<Post>> searchPosts(String query) => _remote.getPosts(search: query);

  @override
  Future<Post> toggleLike(String postId) => _remote.toggleLike(postId);

  @override
  Future<bool> toggleSave(String postId) => _remote.toggleSave(postId);

  @override
  Future<Set<String>> getSavedPostIds() async => (await _remote.getSavedIds()).toSet();

  @override
  Future<List<Post>> getAuthorPosts(String authorId) => _remote.getPosts(authorId: authorId);

  @override
  Future<List<Post>> getSavedPosts() => _remote.getSaved();

  @override
  Future<Post> setPinned(String postId, {required bool pinned}) => _remote.setPinned(postId, pinned);

  @override
  Future<void> delete(String postId) => _remote.delete(postId);

  @override
  Future<Post> recordShare(String postId) => _remote.share(postId);

  @override
  Future<List<Comment>> getComments(String postId) => _remote.getComments(postId);

  @override
  Future<Comment> addComment(String postId, NewComment comment) => _remote.addComment(postId, comment);

  @override
  Future<Comment> reactToComment(String postId, String commentId, String emoji) =>
      _remote.reactToComment(postId, commentId, emoji);

  @override
  Future<Post> pinComment(String postId, String? commentId) => _remote.pinComment(postId, commentId);
}
