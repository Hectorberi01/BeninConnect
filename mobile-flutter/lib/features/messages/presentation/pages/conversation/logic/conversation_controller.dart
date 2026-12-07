import 'dart:async';

import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/messages/di/messages_providers.dart';
import 'package:beninconnect/features/messages/domain/entities/chat_event.dart';
import 'package:beninconnect/features/messages/domain/entities/message.dart';
import 'package:beninconnect/features/messages/domain/entities/outgoing_file.dart';
import 'package:beninconnect/features/messages/presentation/controllers/conversations_controller.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/logic/conversation_state.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/logic/message_list_patcher.dart';
import 'package:beninconnect/features/moderation/di/moderation_providers.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:beninconnect/shared/models/reaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final conversationControllerProvider =
    NotifierProvider.autoDispose.family<ConversationController, ConversationState, String>(ConversationController.new);

/// Une discussion : messages, envoi, réponses, modifications, réactions, pièces jointes.
class ConversationController extends Notifier<ConversationState> {
  ConversationController(this.conversationId);

  final String conversationId;

  String? get _me => ref.read(currentUserProvider)?.id;

  @override
  ConversationState build() {
    final events = ref.watch(chatRealtimeRepositoryProvider).events.listen(_onEvent);
    final conversations = ref.read(conversationsControllerProvider.notifier);
    ref.onDispose(() {
      events.cancel();
      // Hors construction : la liste peut changer d'état.
      Future.microtask(() => conversations.setOpen(null));
    });
    Future.microtask(() {
      conversations.setOpen(conversationId);
      load();
    });
    return const ConversationState();
  }

  Future<void> load() async {
    final getConversation = ref.read(getConversationProvider);
    final getMessages = ref.read(getMessagesProvider);
    try {
      final summary = await getConversation(conversationId);
      final messages = await getMessages(conversationId);
      final blocked = await _isBlockedByMe(summary.other.id);
      if (!ref.mounted) return;
      state = state.copyWith(status: LoadStatus.ready, summary: summary, messages: messages, isBlockedByMe: blocked);
      unawaited(_markRead());
    } catch (error) {
      if (ref.mounted && state.summary == null) {
        state = state.copyWith(status: LoadStatus.failure, errorMessage: AppException.messageOf(error));
      }
    }
  }

  Future<bool> _isBlockedByMe(String userId) async {
    try {
      return (await ref.read(getBlockedMembersProvider)()).any((u) => u.id == userId);
    } catch (_) {
      return false;
    }
  }

  Future<void> _markRead() async {
    final conversations = ref.read(conversationsControllerProvider.notifier);
    try {
      await ref.read(markConversationReadProvider)(conversationId);
      conversations.markRead(conversationId);
    } catch (_) {
      // Compteur mis à jour au prochain chargement.
    }
  }

  void startReply(Message message) => state = state.copyWith(replying: () => message, editing: () => null);

  void startEdit(Message message) => state = state.copyWith(editing: () => message, replying: () => null);

  void cancelContext() => state = state.copyWith(editing: () => null, replying: () => null);

  void setBlocked(bool blocked) => state = state.copyWith(isBlockedByMe: blocked);

  /// Envoie ou enregistre la modification ; renvoie le message d'erreur éventuel.
  Future<String?> submit(String text) async {
    final content = text.trim();
    if (content.isEmpty || state.isSending) return null;
    final editing = state.editing;
    if (editing != null && content == editing.content) {
      cancelContext();
      return null;
    }
    state = state.copyWith(isSending: true);
    try {
      final message = editing != null
          ? await ref.read(editMessageProvider)(conversationId, editing.id, content)
          : await ref.read(sendMessageProvider)(conversationId, content, replyToId: state.replying?.id);
      if (ref.mounted) {
        state = state.copyWith(
          messages: MessageListPatcher.upsert(state.messages, message),
          isSending: false,
          editing: () => null,
          replying: () => null,
        );
      }
      return null;
    } catch (error) {
      if (ref.mounted) state = state.copyWith(isSending: false);
      return AppException.messageOf(error);
    }
  }

  Future<String?> sendFile(OutgoingFile file) async {
    if (state.uploadProgress != null) return null;
    state = state.copyWith(uploadProgress: () => 0);
    try {
      final message = await ref.read(sendAttachmentProvider)(
        conversationId,
        file,
        replyToId: state.replying?.id,
        onProgress: (ratio) {
          if (ref.mounted) state = state.copyWith(uploadProgress: () => ratio);
        },
      );
      if (ref.mounted) {
        state = state.copyWith(
          messages: MessageListPatcher.upsert(state.messages, message),
          uploadProgress: () => null,
          replying: () => null,
        );
      }
      return null;
    } catch (error) {
      if (ref.mounted) state = state.copyWith(uploadProgress: () => null);
      return AppException.messageOf(error);
    }
  }

  /// Mise à jour immédiate, annulée si l'API refuse.
  Future<String?> react(Message message, String emoji) async {
    final me = _me;
    if (me == null) return null;
    final previous = state.messages;
    state = state.copyWith(
      messages: MessageListPatcher.upsert(
        previous,
        message.copyWith(reactions: Reactions.toggle(message.reactions, me, emoji)),
      ),
    );
    try {
      final updated = await ref.read(reactToMessageProvider)(conversationId, message.id, emoji);
      if (ref.mounted) state = state.copyWith(messages: MessageListPatcher.upsert(state.messages, updated));
      return null;
    } catch (error) {
      if (ref.mounted) state = state.copyWith(messages: previous);
      return AppException.messageOf(error);
    }
  }

  Future<String?> delete(Message message) async {
    try {
      final updated = await ref.read(deleteMessageProvider)(conversationId, message.id);
      if (ref.mounted) {
        state = state.copyWith(
          messages: MessageListPatcher.upsert(state.messages, updated),
          editing: state.editing?.id == message.id ? () => null : null,
        );
      }
      return null;
    } catch (error) {
      return AppException.messageOf(error);
    }
  }

  void _onEvent(ChatEvent event) {
    if (state.status != LoadStatus.ready) return;
    switch (event) {
      case MessageCreated(:final message) when message.conversationId == conversationId:
        state = state.copyWith(messages: MessageListPatcher.upsert(state.messages, message));
        if (message.senderId != _me) unawaited(_markRead());
      case MessageUpdated(:final message) when message.conversationId == conversationId:
        state = state.copyWith(messages: MessageListPatcher.upsert(state.messages, message));
      case ConversationRead(:final conversationId, :final readerId)
          when conversationId == this.conversationId && readerId != _me:
        state = state.copyWith(messages: MessageListPatcher.markReadBy(state.messages, readerId));
      case RealtimeReconnected():
        unawaited(load());
      default:
        break;
    }
  }
}
