import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/core/ui/confirm_dialog.dart';
import 'package:beninconnect/core/ui/info_dialog.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/media/domain/entities/capture_source.dart';
import 'package:beninconnect/features/messages/di/messages_providers.dart';
import 'package:beninconnect/features/messages/domain/entities/message.dart';
import 'package:beninconnect/features/messages/domain/entities/outgoing_file.dart';
import 'package:beninconnect/features/messages/presentation/controllers/typing_controller.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/logic/attachment_choice.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/logic/chat_rows.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/logic/conversation_controller.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/logic/conversation_menu_flow.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/logic/conversation_state.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/logic/conversation_status.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/logic/message_action.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/logic/message_sheet_result.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/logic/voice_recording_controller.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/widgets/chat_header.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/widgets/chat_input_area.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/widgets/chat_locked_bar.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/widgets/day_separator.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/widgets/message_actions_sheet.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/widgets/message_bubble.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/widgets/typing_indicator.dart';
import 'package:beninconnect/features/moderation/presentation/controllers/moderation_flows.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:beninconnect/shared/models/reaction.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Discussion avec un membre (ou l'équipe BéninConnect).
class ConversationPage extends ConsumerStatefulWidget {
  const ConversationPage({super.key, required this.conversationId});

  final String conversationId;

  @override
  ConsumerState<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends ConsumerState<ConversationPage> {
  final _text = TextEditingController();
  final _focus = FocusNode();

  /// Pour faire défiler jusqu'au message cité.
  final _keys = <String, GlobalKey>{};

  ConversationController get _controller =>
      ref.read(conversationControllerProvider(widget.conversationId).notifier);

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _toast(String? error) {
    if (error != null) AppToast.show(error, kind: ToastKind.error);
  }

  Future<void> _submit() async {
    final error = await _controller.submit(_text.text);
    if (error == null) {
      _text.clear();
    } else {
      _toast(error);
    }
  }

  void _cancelContext(ConversationState state) {
    if (state.editing != null) _text.clear();
    _controller.cancelContext();
  }

  Future<void> _sendFile(OutgoingFile file) async => _toast(await _controller.sendFile(file));

  Future<void> _attach() async {
    final choice = await AttachmentChoiceSheet.show(context);
    if (choice == null) return;
    final picker = ref.read(attachmentPickerRepositoryProvider);
    try {
      final file = switch (choice) {
        AttachmentChoice.library => await picker.pickPhoto(CaptureSource.library),
        AttachmentChoice.camera => await picker.pickPhoto(CaptureSource.camera),
        AttachmentChoice.pdf => await picker.pickPdf(),
      };
      if (file != null) await _sendFile(file);
    } catch (error) {
      _toast(AppException.messageOf(error));
    }
  }

  Future<void> _startRecording() async {
    try {
      final started = await ref.read(voiceRecordingControllerProvider.notifier).start(onAutoStop: _sendFile);
      if (!started && mounted) {
        await InfoDialog.show(
          context,
          title: 'Accès au micro refusé',
          message: 'Autorisez BéninConnect à utiliser le micro dans les Réglages de votre téléphone '
              'pour envoyer un message vocal.',
        );
      }
    } catch (_) {
      _toast("Impossible de démarrer l'enregistrement.");
    }
  }

  Future<void> _finishRecording({required bool send}) async {
    final voice = ref.read(voiceRecordingControllerProvider.notifier);
    if (!send) return voice.cancel();
    final file = await voice.stop();
    if (file == null) {
      AppToast.show('Message vocal trop court.');
    } else {
      await _sendFile(file);
    }
  }

  Future<void> _onLongPress(Message message, ConversationState state, String me) async {
    final result = await MessageActionsSheet.show(
      context,
      currentReaction: Reactions.mineOf(message.reactions, me),
      actions: MessageAction.availableFor(message, me: me, locked: state.isLocked),
    );
    switch (result) {
      case null:
        return;
      case ReactionChosen(:final emoji):
        _toast(await _controller.react(message, emoji));
      case ActionChosen(action: MessageAction.reply):
        _controller.startReply(message);
        _focus.requestFocus();
      case ActionChosen(action: MessageAction.edit):
        _controller.startEdit(message);
        _text.text = message.content;
        _focus.requestFocus();
      case ActionChosen(action: MessageAction.delete):
        await _askDelete(message, state);
    }
  }

  Future<void> _askDelete(Message message, ConversationState state) async {
    final other = state.summary!.other.firstName;
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Supprimer le message ?',
      message: 'Il sera remplacé par « Message supprimé » pour vous et $other.',
      confirmLabel: 'Supprimer',
      destructive: true,
    );
    if (!confirmed) return;
    if (state.editing?.id == message.id) _text.clear();
    _toast(await _controller.delete(message));
  }

  void _goToMessage(String messageId) {
    final target = _keys[messageId]?.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(target, alignment: 0.4, duration: const Duration(milliseconds: 300));
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserProvider);
    if (me == null) return const SizedBox.shrink();
    final state = ref.watch(conversationControllerProvider(widget.conversationId));

    return Scaffold(
      body: ScreenBackground(
        child: switch (state.status) {
          LoadStatus.loading => const Column(
              children: [ScreenHeader(title: 'Discussion'), Expanded(child: LoadingView())],
            ),
          LoadStatus.failure => Column(
              children: [
                const ScreenHeader(title: 'Discussion'),
                Expanded(
                  child: Center(child: ErrorStateView(message: state.errorMessage ?? '', onRetry: _controller.load)),
                ),
              ],
            ),
          LoadStatus.ready => _chat(state, me.id),
        },
      ),
    );
  }

  Widget _chat(ConversationState state, String me) {
    final summary = state.summary!;
    final other = summary.other;
    final locked = state.isLocked;
    final typing = ref.watch(isTypingProvider(widget.conversationId)) && !locked;
    final status = ConversationStatus.of(summary, typing: typing, locked: locked);
    final recording = ref.watch(voiceRecordingControllerProvider);
    final rows = ChatRows.build(state.messages).reversed.toList();
    String authorOf(String senderId) => senderId == me ? 'Vous' : other.firstName;

    return Column(
      children: [
        ChatHeader(
          other: other,
          status: status.text,
          statusHighlighted: status.highlighted,
          online: summary.otherOnline && !locked && !other.isOfficial,
          onBack: () => context.canPop() ? context.pop() : context.go(AppRoutes.messages),
          onProfile: other.isOfficial ? null : () => context.push(AppRoutes.user(other.id)),
          onMenu: () => ConversationMenuFlow.open(
            context,
            ref,
            conversationId: widget.conversationId,
            other: other,
            isBlockedByMe: state.isBlockedByMe,
          ),
        ),
        Expanded(
          child: state.messages.isEmpty
              ? Center(
                  child: other.isOfficial
                      ? const EmptyStateView(
                          icon: Icons.support_agent,
                          title: 'Comment pouvons-nous vous aider ?',
                          message: "Une question, une idée, un problème ? Écrivez-nous ici : l'équipe "
                              'BéninConnect vous répond dans cette discussion.',
                        )
                      : EmptyStateView(
                          icon: Icons.waving_hand_outlined,
                          title: 'Dites bonjour !',
                          message: 'Envoyez votre premier message à ${other.firstName}.',
                        ),
                )
              : ListView.builder(
                  // Inversée : le dernier message reste en bas.
                  reverse: true,
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.only(top: 12, bottom: 16),
                  itemCount: rows.length + (typing ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (typing && index == 0) return TypingIndicator(firstName: other.firstName);
                    return switch (rows[index - (typing ? 1 : 0)]) {
                      DayRow(:final label) => DaySeparator(label: label),
                      MessageRow(:final message) => MessageBubble(
                          key: _keys.putIfAbsent(message.id, GlobalKey.new),
                          message: message,
                          mine: message.senderId == me,
                          currentUserId: me,
                          replyAuthor: authorOf,
                          onLongPress: () => _onLongPress(message, state, me),
                          onToggleReaction: (emoji) async => _toast(await _controller.react(message, emoji)),
                          onReplyTap: _goToMessage,
                        ),
                    };
                  },
                ),
        ),
        if (locked)
          ChatLockedBar(
            otherName: other.displayName,
            blockedByMe: state.isBlockedByMe,
            onUnblock: () async {
              if (await ModerationFlows.unblock(context, ref, other)) _controller.setBlocked(false);
            },
          )
        else
          ChatInputArea(
            controller: _text,
            focusNode: _focus,
            editing: state.editing,
            replying: state.replying,
            replyingTo: state.replying?.senderId == me ? 'vous-même' : other.firstName,
            uploadProgress: state.uploadProgress,
            isSending: state.isSending,
            recording: recording,
            onCancelContext: () => _cancelContext(state),
            onAttach: _attach,
            onSend: _submit,
            onRecord: _startRecording,
            onCancelRecording: () => _finishRecording(send: false),
            onSendRecording: () => _finishRecording(send: true),
            onChanged: (text) {
              if (text.trim().isNotEmpty && state.editing == null) {
                ref.read(typingControllerProvider.notifier).notifyTyping(widget.conversationId);
              }
            },
          ),
      ],
    );
  }
}
