import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/posts/di/posts_providers.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_events.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_list_patcher.dart';
import 'package:beninconnect/features/posts/presentation/pages/hashtag/logic/hashtag_state.dart';
import 'package:beninconnect/features/users/di/users_providers.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final hashtagControllerProvider =
    NotifierProvider.autoDispose.family<HashtagController, HashtagState, String>(HashtagController.new);

/// Publications qui utilisent un hashtag (sans #, en minuscules).
class HashtagController extends Notifier<HashtagState> {
  HashtagController(this.tag);

  final String tag;

  @override
  HashtagState build() {
    final events = ref.watch(postEventBusProvider).stream.listen(_onPostEvent);
    ref.onDispose(events.cancel);
    Future.microtask(load);
    return const HashtagState();
  }

  Future<void> load() async {
    if (!ref.mounted) return;
    final getPosts = ref.read(getTagPostsProvider);
    final getUsers = ref.read(getUsersByIdsProvider);
    try {
      final posts = await getPosts(tag);
      final authors = await getUsers(posts.map((p) => p.authorId));
      if (ref.mounted) state = HashtagState(status: LoadStatus.ready, posts: posts, authors: authors);
    } catch (error) {
      if (ref.mounted) {
        state = state.copyWith(status: LoadStatus.failure, errorMessage: AppException.messageOf(error));
      }
    }
  }

  void _onPostEvent(PostEvent event) =>
      state = state.copyWith(posts: PostListPatcher.apply(state.posts, event));
}
