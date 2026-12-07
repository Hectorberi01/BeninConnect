import 'package:beninconnect/core/network/api_client.dart';
import 'package:beninconnect/features/posts/data/models/comment_model.dart';
import 'package:beninconnect/features/posts/data/models/post_model.dart';
import 'package:beninconnect/features/posts/domain/entities/comment.dart';
import 'package:beninconnect/features/posts/domain/entities/new_comment.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/domain/entities/post_draft.dart';

/// Appels HTTP de api/posts.
class PostsRemoteDataSource {
  PostsRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Post> getPost(String id) async => _post(await _api.get('api/posts/$id'));

  Future<Post> createPost(PostDraft draft) async =>
      _post(await _api.post('api/posts', body: {..._draftJson(draft), 'communityId': draft.communityId}));

  Future<Post> updatePost(String id, PostDraft draft) async => _post(await _api.put('api/posts/$id', body: _draftJson(draft)));

  Map<String, Object?> _draftJson(PostDraft d) => {
        'content': d.content,
        'imagePath': d.imagePath,
        'visibility': PostModel.visibilityToJson(d.visibility),
        'videoPath': d.videoPath,
        'images': d.images,
        'mentions': d.mentionIds,
      };

  Future<List<Post>> getPosts({String? communityId, String? tag, String? authorId, String? search}) async =>
      postListFromJson(
        await _api.get(
          'api/posts',
          query: {'communityId': ?communityId, 'tag': ?tag, 'authorId': ?authorId, 'search': ?search},
        ),
      );

  Future<List<Post>> getSaved() async => postListFromJson(await _api.get('api/posts/saved'));

  Future<Post> toggleLike(String id) async => _post(await _api.post('api/posts/$id/like'));

  Future<bool> toggleSave(String id) async =>
      (await _api.post('api/posts/$id/save') as Map<String, Object?>)['saved'] == true;

  Future<List<String>> getSavedIds() async =>
      (await _api.get('api/posts/saved/ids') as List<Object?>).whereType<String>().toList();

  Future<Post> setPinned(String id, bool pinned) async =>
      _post(pinned ? await _api.post('api/posts/$id/pin') : await _api.delete('api/posts/$id/pin'));

  Future<void> delete(String id) => _api.delete('api/posts/$id');

  Future<Post> share(String id) async => _post(await _api.post('api/posts/$id/share'));

  Future<List<Comment>> getComments(String id) async => (await _api.get('api/posts/$id/comments') as List<Object?>)
      .cast<Map<String, Object?>>()
      .map(CommentModel.fromJson)
      .toList();

  Future<Comment> addComment(String id, NewComment comment) async => CommentModel.fromJson(
        await _api.post(
          'api/posts/$id/comments',
          body: {'content': comment.content, 'parentId': comment.parentId, 'mentions': comment.mentionIds},
        ) as Map<String, Object?>,
      );

  Future<Comment> reactToComment(String postId, String commentId, String emoji) async => CommentModel.fromJson(
        await _api.post('api/posts/$postId/comments/$commentId/reactions', body: {'emoji': emoji})
            as Map<String, Object?>,
      );

  Future<Post> pinComment(String id, String? commentId) async =>
      _post(await _api.put('api/posts/$id/pinned-comment', body: {'commentId': commentId}));

  Post _post(Object? json) => PostModel.fromJson(json! as Map<String, Object?>);
}
