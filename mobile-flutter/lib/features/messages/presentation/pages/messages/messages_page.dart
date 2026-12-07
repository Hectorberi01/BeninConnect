import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/core/ui/confirm_dialog.dart';
import 'package:beninconnect/core/ui/layout_metrics.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/messages/domain/entities/conversation_summary.dart';
import 'package:beninconnect/features/messages/domain/rules/message_preview.dart';
import 'package:beninconnect/features/messages/presentation/controllers/conversation_launcher.dart';
import 'package:beninconnect/features/messages/presentation/controllers/conversations_controller.dart';
import 'package:beninconnect/features/messages/presentation/pages/messages/logic/messages_list.dart';
import 'package:beninconnect/features/messages/presentation/pages/messages/widgets/conversation_tile.dart';
import 'package:beninconnect/features/messages/presentation/pages/messages/widgets/support_tile.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Onglet Messages : équipe BéninConnect épinglée, recherche, discussions.
class MessagesPage extends ConsumerStatefulWidget {
  const MessagesPage({super.key});

  @override
  ConsumerState<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends ConsumerState<MessagesPage> {
  final _search = TextEditingController();
  var _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final error = await ref.read(conversationsControllerProvider.notifier).load();
    if (error != null) AppToast.show(error, kind: ToastKind.error);
  }

  Future<void> _askDelete(ConversationSummary s) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Supprimer la discussion ?',
      message: 'Elle disparaît de votre liste avec ses messages. ${s.other.firstName} garde son historique ; '
          'un nouveau message la fera réapparaître.',
      confirmLabel: 'Supprimer',
      destructive: true,
    );
    if (!confirmed) return;
    final error = await ref.read(conversationsControllerProvider.notifier).remove(s.id);
    if (error != null) AppToast.show(error, kind: ToastKind.error);
  }

  void _openSupport(ConversationSummary? support) => support == null
      ? ConversationLauncher.support(context, ref)
      : context.push(AppRoutes.conversation(support.id));

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserProvider);
    if (me == null) return const SizedBox.shrink();
    final state = ref.watch(conversationsControllerProvider);
    final list = MessagesList.of(state.items, query: _query, me: me.id);

    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            ScreenHeader(
              title: 'Messages',
              showBack: false,
              actions: [
                IconButton(
                  tooltip: 'Nouvelle conversation',
                  icon: Icon(Icons.edit_square, color: context.colors.primary),
                  onPressed: () => context.push(AppRoutes.newConversation),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: SearchField(
                controller: _search,
                placeholder: 'Rechercher une conversation',
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            Expanded(
              child: switch (state.status) {
                LoadStatus.loading => const LoadingView(label: 'Chargement des conversations…'),
                LoadStatus.failure => Center(
                    child: ErrorStateView(message: state.errorMessage ?? '', onRetry: _refresh),
                  ),
                LoadStatus.ready => RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView(
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.only(bottom: LayoutMetrics.tabBarSpace(context)),
                      children: [
                        if (list.showSupport)
                          SupportTile(
                            summary: list.support,
                            preview: list.support == null ? null : MessagePreview.ofSummary(list.support!, me.id),
                            onTap: () => _openSupport(list.support),
                          ),
                        for (final s in list.others)
                          ConversationTile(
                            key: ValueKey(s.id),
                            summary: s,
                            preview: MessagePreview.ofSummary(s, me.id),
                            onTap: () => context.push(AppRoutes.conversation(s.id)),
                            onLongPress: () => _askDelete(s),
                          ),
                        if (list.others.isEmpty)
                          _query.trim().isNotEmpty
                              ? const EmptyStateView(icon: Icons.search_off, title: 'Aucune conversation trouvée')
                              : EmptyStateView(
                                  icon: Icons.chat_bubble_outline,
                                  title: 'Aucune conversation',
                                  message: 'Écrivez à un membre de la communauté pour commencer.',
                                  actionLabel: 'Nouvelle conversation',
                                  onAction: () => context.push(AppRoutes.newConversation),
                                ),
                      ],
                    ),
                  ),
              },
            ),
          ],
        ),
      ),
    );
  }
}
