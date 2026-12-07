import 'package:beninconnect/core/network/network_providers.dart';
import 'package:beninconnect/features/posts/data/datasources/posts_remote_data_source.dart';
import 'package:beninconnect/features/posts/data/repositories/posts_repository_impl.dart';
import 'package:beninconnect/features/posts/domain/repositories/posts_repository.dart';
import 'package:beninconnect/features/posts/domain/usecases/add_comment.dart';
import 'package:beninconnect/features/posts/domain/usecases/create_post.dart';
import 'package:beninconnect/features/posts/domain/usecases/update_post.dart';
import 'package:beninconnect/features/posts/domain/usecases/delete_post.dart';
import 'package:beninconnect/features/posts/domain/usecases/get_author_posts.dart';
import 'package:beninconnect/features/posts/domain/usecases/get_comments.dart';
import 'package:beninconnect/features/posts/domain/usecases/get_saved_posts.dart';
import 'package:beninconnect/features/posts/domain/usecases/get_community_posts.dart';
import 'package:beninconnect/features/posts/domain/usecases/get_post.dart';
import 'package:beninconnect/features/posts/domain/usecases/get_saved_post_ids.dart';
import 'package:beninconnect/features/posts/domain/usecases/get_tag_posts.dart';
import 'package:beninconnect/features/posts/domain/usecases/pin_comment.dart';
import 'package:beninconnect/features/posts/domain/usecases/react_to_comment.dart';
import 'package:beninconnect/features/posts/domain/usecases/record_post_share.dart';
import 'package:beninconnect/features/posts/domain/usecases/set_post_pinned.dart';
import 'package:beninconnect/features/posts/domain/usecases/toggle_post_like.dart';
import 'package:beninconnect/features/posts/domain/usecases/toggle_post_save.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final postsRemoteDataSourceProvider = Provider<PostsRemoteDataSource>(
  (ref) => PostsRemoteDataSource(ref.watch(apiClientProvider)),
);

final postsRepositoryProvider = Provider<PostsRepository>(
  (ref) => PostsRepositoryImpl(ref.watch(postsRemoteDataSourceProvider)),
);

PostsRepository _repo(Ref ref) => ref.watch(postsRepositoryProvider);

final getPostProvider = Provider((ref) => GetPost(_repo(ref)));
final getCommunityPostsProvider = Provider((ref) => GetCommunityPosts(_repo(ref)));
final getTagPostsProvider = Provider((ref) => GetTagPosts(_repo(ref)));
final togglePostLikeProvider = Provider((ref) => TogglePostLike(_repo(ref)));
final togglePostSaveProvider = Provider((ref) => TogglePostSave(_repo(ref)));
final getSavedPostIdsProvider = Provider((ref) => GetSavedPostIds(_repo(ref)));
final setPostPinnedProvider = Provider((ref) => SetPostPinned(_repo(ref)));
final deletePostProvider = Provider((ref) => DeletePost(_repo(ref)));
final recordPostShareProvider = Provider((ref) => RecordPostShare(_repo(ref)));
final getCommentsProvider = Provider((ref) => GetComments(_repo(ref)));
final addCommentProvider = Provider((ref) => AddComment(_repo(ref)));
final reactToCommentProvider = Provider((ref) => ReactToComment(_repo(ref)));
final pinCommentProvider = Provider((ref) => PinComment(_repo(ref)));
final createPostProvider = Provider((ref) => CreatePost(_repo(ref)));
final updatePostProvider = Provider((ref) => UpdatePost(_repo(ref)));
final getAuthorPostsProvider = Provider((ref) => GetAuthorPosts(_repo(ref)));
final getSavedPostsProvider = Provider((ref) => GetSavedPosts(_repo(ref)));
