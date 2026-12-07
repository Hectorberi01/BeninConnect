import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/messages/presentation/controllers/conversations_controller.dart';
import 'package:beninconnect/features/messages/presentation/controllers/member_picker_filter.dart';
import 'package:beninconnect/features/messages/presentation/pages/post_send/logic/post_send_controller.dart';
import 'package:beninconnect/features/messages/presentation/pages/post_send/widgets/post_send_member_tile.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/features/users/presentation/controllers/user_search_provider.dart';
import 'package:beninconnect/shared/widgets/app_text_field.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/search_field.dart';
import 'package:beninconnect/shared/widgets/shared_post_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Envoi d'une publication à des membres (discussions récentes d'abord).
class PostSendPage extends ConsumerStatefulWidget {
  const PostSendPage({super.key, required this.postId});

  final String postId;

  @override
  ConsumerState<PostSendPage> createState() => _PostSendPageState();
}

class _PostSendPageState extends ConsumerState<PostSendPage> {
  final _search = TextEditingController();
  final _note = TextEditingController();
  var _query = '';

  @override
  void dispose() {
    _search.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _send(User user) async {
    final outcome = await ref
        .read(postSendControllerProvider(widget.postId).notifier)
        .sendTo(user.id, user.displayName, note: _note.text);
    if (outcome != null) {
      AppToast.show(outcome.message, kind: outcome.isSuccess ? ToastKind.success : ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserProvider);
    if (me == null) return const SizedBox.shrink();
    final users = ref.watch(userSearchProvider(''));
    final conversations = ref.watch(conversationsControllerProvider.select((s) => s.items));
    final sendState = ref.watch(postSendControllerProvider(widget.postId));
    final recent = [for (final s in conversations) if (!s.isBlocked) s.other];
    final blocked = {for (final s in conversations) if (s.isBlocked) s.other.id};

    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            const ScreenHeader(title: 'Envoyer à un membre'),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                children: [
                  SharedPostPreview(postId: widget.postId),
                  const SizedBox(height: 10),
                  AppTextField(
                    controller: _note,
                    placeholder: 'Ajouter un message (facultatif)',
                    maxLength: 500,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  SearchField(
                    controller: _search,
                    placeholder: 'Rechercher un membre',
                    onChanged: (value) => setState(() => _query = value),
                  ),
                ],
              ),
            ),
            Expanded(
              child: switch (users) {
                AsyncData(:final value) => () {
                    final people = MemberPickerFilter.apply(
                      [...recent, ...value],
                      query: _query,
                      me: me.id,
                      hidden: blocked,
                    );
                    if (people.isEmpty) {
                      return const EmptyStateView(icon: Icons.person_search_outlined, title: 'Aucun membre trouvé');
                    }
                    return ListView(
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 16),
                      children: [
                        for (final user in people)
                          PostSendMemberTile(
                            user: user,
                            subtitle: MemberPickerFilter.subtitleOf(user),
                            sent: sendState.sentTo.contains(user.id),
                            sending: sendState.sendingTo == user.id,
                            onSend: () => _send(user),
                          ),
                      ],
                    );
                  }(),
                AsyncError(:final error) => Center(
                    child: ErrorStateView(
                      message: AppException.messageOf(error),
                      onRetry: () => ref.invalidate(userSearchProvider('')),
                    ),
                  ),
                _ => const LoadingView(),
              },
            ),
          ],
        ),
      ),
    );
  }
}
