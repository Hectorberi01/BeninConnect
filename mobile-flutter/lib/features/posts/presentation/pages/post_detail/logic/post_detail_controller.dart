import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/communities/di/communities_providers.dart';
import 'package:beninconnect/features/posts/di/posts_providers.dart';
import 'package:beninconnect/features/posts/domain/entities/comment.dart';
import 'package:beninconnect/features/posts/domain/entities/new_comment.dart';
import 'package:beninconnect/features/posts/domain/social_text/mention_editing.dart';
import 'package:beninconnect/features/posts/domain/social_text/social_text_parser.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_actions.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_events.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_detail/logic/post_detail_state.dart';
import 'package:beninconnect/features/users/di/users_providers.dart';
import 'package:beninconnect/shared/models/action_outcome.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:beninconnect/shared/models/reaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final postDetailControllerProvider = NotifierProvider.autoDispose
    .family<PostDetailController, PostDetailState, String>(PostDetailController.new);

/// Publication, commentaires, réponses, réactions et épingle.
class PostDetailController extends Notifier<PostDetailState> {
  PostDetailController(this.postId);

  final String postId;

  @override
  PostDetailState build() {
    final events = ref.watch(postEventBusProvider).stream.listen(_onPostEvent);
    ref.onDispose(events.cancel);
    Future.microtask(load);
    return const PostDetailState();
  }

  void _onPostEvent(PostEvent event) {
    if (event is PostChanged && event.post.id == postId) state = state.copyWith(post: event.post);
  }

  String? get _userId => ref.read(sessionControllerProvider).user?.id;

  Future<void> load() async {
    if (!ref.mounted) return;
    final getPost = ref.read(getPostProvider);
    final getCommunities = ref.read(getCommunitiesByIdsProvider);
    try {
      final post = await getPost(postId);
      final communityId = post.communityId;
      String? communityName;
      if (communityId != null) {
        try {
          communityName = (await getCommunities([communityId]))[communityId]?.name;
        } catch (_) {
          // Nom de communauté facultatif.
        }
      }
      if (!ref.mounted) return;
      state = state.copyWith(post: post, communityName: communityName);
      await _loadComments(extraUserIds: [post.authorId]);
      if (ref.mounted) state = state.copyWith(status: LoadStatus.ready);
    } catch (error) {
      if (ref.mounted && state.status != LoadStatus.ready) {
        state = state.copyWith(status: LoadStatus.failure, errorMessage: AppException.messageOf(error));
      }
    }
  }

  Future<void> _loadComments({List<String> extraUserIds = const []}) async {
    final getComments = ref.read(getCommentsProvider);
    final getUsers = ref.read(getUsersByIdsProvider);
    final comments = await getComments(postId);
    if (!ref.mounted) return;
    final missing = {...extraUserIds, ...comments.map((c) => c.authorId)}.where((id) => !state.users.containsKey(id));
    final users = await getUsers(missing);
    if (ref.mounted) state = state.copyWith(comments: comments, users: {...state.users, ...users});
  }

  void toggleThread(String rootId) {
    final expanded = {...state.expandedThreads};
    if (!expanded.remove(rootId)) expanded.add(rootId);
    state = state.copyWith(expandedThreads: expanded);
  }

  /// Prépare une réponse ; renvoie le début du brouillon (« @Prénom Nom »).
  String startReply(Comment comment) {
    final author = state.users[comment.authorId];
    state = state.copyWith(replyTo: () => comment);
    if (author == null || author.id == _userId) return '';
    addMention((id: author.id, displayName: author.displayName));
    return '@${author.displayName} ';
  }

  void cancelReply() => state = state.copyWith(replyTo: () => null, chosenMentions: const []);

  void addMention(MentionTarget member) {
    if (state.chosenMentions.any((m) => m.id == member.id)) return;
    state = state.copyWith(chosenMentions: [...state.chosenMentions, member]);
  }

  /// Vrai si le commentaire est publié (le brouillon peut être vidé).
  Future<bool> send(String text) async {
    final content = text.trim();
    if (content.isEmpty || state.isSending) return false;
    final parent = state.replyTo;
    final addComment = ref.read(addCommentProvider);
    final getPost = ref.read(getPostProvider);
    final actions = ref.read(postActionsProvider);
    state = state.copyWith(isSending: true);
    try {
      await addComment(
        postId,
        NewComment(
          content: content,
          parentId: parent?.parentId ?? parent?.id,
          mentionIds: MentionEditing.keptIds(content, state.chosenMentions),
        ),
      );
      await _loadComments();
      // Nombre de commentaires à jour sur les autres écrans.
      actions.publish(await getPost(postId));
      if (!ref.mounted) return true;
      state = state.copyWith(
        isSending: false,
        replyTo: () => null,
        chosenMentions: const [],
        expandedThreads: parent == null ? null : {...state.expandedThreads, parent.parentId ?? parent.id},
      );
      return true;
    } catch (error) {
      if (ref.mounted) state = state.copyWith(isSending: false, sendError: AppException.messageOf(error));
      return false;
    }
  }

  /// Réaction optimiste, annulée si l'API refuse. Renvoie le message d'erreur éventuel.
  Future<String?> react(Comment comment, String emoji) async {
    final userId = _userId;
    if (userId == null) return null;
    final reactToComment = ref.read(reactToCommentProvider);
    _replaceComment(comment.withReactions(Reactions.toggle(comment.reactions, userId, emoji)));
    try {
      final updated = await reactToComment(postId, comment.id, emoji);
      if (ref.mounted) _replaceComment(updated);
      return null;
    } catch (error) {
      if (ref.mounted) _replaceComment(comment);
      return AppException.messageOf(error);
    }
  }

  /// comment null : retire l'épingle.
  Future<ActionOutcome> pin(Comment? comment) async {
    final pinComment = ref.read(pinCommentProvider);
    final actions = ref.read(postActionsProvider);
    try {
      actions.publish(await pinComment(postId, comment?.id));
      return ActionOutcome.success(comment == null ? 'Commentaire désépinglé.' : 'Commentaire épinglé.');
    } catch (error) {
      return ActionOutcome.failure(AppException.messageOf(error));
    }
  }

  void _replaceComment(Comment comment) => state = state.copyWith(
        comments: [for (final c in state.comments) c.id == comment.id ? comment : c],
      );
}
