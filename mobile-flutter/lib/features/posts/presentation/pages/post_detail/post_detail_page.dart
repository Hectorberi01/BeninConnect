import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/core/ui/reaction_picker.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/posts/domain/entities/comment.dart';
import 'package:beninconnect/features/posts/domain/social_text/mention_editing.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_detail/logic/comment_menu_flow.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_detail/logic/comment_thread_builder.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_detail/logic/post_detail_controller.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_detail/logic/post_detail_state.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_detail/widgets/comment_composer.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_detail/widgets/comments_header.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_detail/widgets/comments_list_sliver.dart';
import 'package:beninconnect/shared/widgets/mention_suggestions.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:beninconnect/shared/models/reaction.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/interactive_post_card.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Publication et ses commentaires.
class PostDetailPage extends ConsumerStatefulWidget {
  const PostDetailPage({super.key, required this.postId, this.focusComments = false});

  final String postId;

  /// Ouverte depuis l'icône commentaire : la liste s'arrête sur les commentaires.
  final bool focusComments;

  @override
  ConsumerState<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends ConsumerState<PostDetailPage> {
  final _draft = TextEditingController();
  final _focus = FocusNode();
  final _commentsKey = GlobalKey();
  bool _scrolledToComments = false;

  PostDetailController get _controller => ref.read(postDetailControllerProvider(widget.postId).notifier);

  @override
  void initState() {
    super.initState();
    // Bouton « Publier » et suggestions de mention suivent la saisie.
    _draft.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _draft.dispose();
    _focus.dispose();
    super.dispose();
  }

  int get _cursor => _draft.selection.isValid ? _draft.selection.end : _draft.text.length;

  void _setDraft(String text, int cursor) =>
      _draft.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: cursor));

  void _insertEmoji(String emoji) {
    final cursor = _cursor;
    _setDraft(_draft.text.substring(0, cursor) + emoji + _draft.text.substring(cursor), cursor + emoji.length);
    _focus.requestFocus();
  }

  void _pickMention(User user) {
    final member = (id: user.id, displayName: user.displayName);
    final next = MentionEditing.insert(_draft.text, _cursor, member);
    _setDraft(next.text, next.cursor);
    _controller.addMention(member);
  }

  void _reply(Comment comment) {
    final prefix = _controller.startReply(comment);
    _setDraft(prefix, prefix.length);
    _focus.requestFocus();
  }

  void _cancelReply() {
    _controller.cancelReply();
    _draft.clear();
  }

  Future<void> _send() async {
    if (await _controller.send(_draft.text)) _draft.clear();
  }

  Future<void> _react(Comment comment, String emoji) async {
    final error = await _controller.react(comment, emoji);
    if (error != null) AppToast.show(error, kind: ToastKind.error);
  }

  Future<void> _pickReaction(Comment comment, String userId) async {
    final emoji = await ReactionPicker.show(context, current: Reactions.mineOf(comment.reactions, userId));
    if (emoji != null) await _react(comment, emoji);
  }

  void _scrollToCommentsOnce() {
    if (!widget.focusComments || _scrolledToComments) return;
    _scrolledToComments = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _commentsKey.currentContext;
      if (target != null) Scrollable.ensureVisible(target, duration: const Duration(milliseconds: 300));
    });
  }

  void _leave() {
    if (context.canPop()) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserProvider);
    if (me == null) return const SizedBox.shrink();
    final state = ref.watch(postDetailControllerProvider(widget.postId));

    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            const ScreenHeader(title: 'Publication'),
            Expanded(
              child: switch (state.status) {
                LoadStatus.loading => const LoadingView(),
                LoadStatus.failure => Center(
                    child: ErrorStateView(message: state.errorMessage ?? '', onRetry: _controller.load),
                  ),
                LoadStatus.ready => _content(state, me),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(PostDetailState state, User me) {
    _scrollToCommentsOnce();
    final post = state.post!;
    final replyTo = state.replyTo;
    final mention = MentionEditing.queryAt(_draft.text, _cursor);

    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.only(top: 16),
                sliver: SliverToBoxAdapter(
                  child: InteractivePostCard(
                    post: post,
                    author: state.users[post.authorId],
                    communityName: state.communityName,
                    detailed: true,
                    onComment: _focus.requestFocus,
                    onLeave: _leave,
                  ),
                ),
              ),
              SliverToBoxAdapter(child: CommentsHeader(key: _commentsKey, count: state.comments.length)),
              CommentsListSliver(
                rows: CommentThreadBuilder.build(
                  comments: state.comments,
                  pinnedCommentId: post.pinnedCommentId,
                  expanded: state.expandedThreads,
                ),
                users: state.users,
                currentUserId: me.id,
                postAuthorId: post.authorId,
                onReply: _reply,
                onReact: _react,
                onLongPress: (comment) => _pickReaction(comment, me.id),
                onMenu: (comment, author, isPinned) => CommentMenuFlow.open(
                  context,
                  ref,
                  controller: _controller,
                  comment: comment,
                  author: author,
                  canPin: post.authorId == me.id && !comment.isReply,
                  isPinned: isPinned,
                  isMine: comment.authorId == me.id,
                ),
                onToggleThread: _controller.toggleThread,
                onAuthorTap: (authorId) => context.push(AppRoutes.user(authorId)),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
            ],
          ),
        ),
        if (mention != null && mention.query.isNotEmpty)
          MentionSuggestions(query: mention.query, onPicked: _pickMention),
        CommentComposer(
          me: me,
          controller: _draft,
          focusNode: _focus,
          isSending: state.isSending,
          error: state.sendError,
          replyingTo: replyTo == null ? null : (state.users[replyTo.authorId]?.displayName ?? 'un commentaire'),
          onSend: _send,
          onEmoji: _insertEmoji,
          onCancelReply: _cancelReply,
        ),
      ],
    );
  }
}
