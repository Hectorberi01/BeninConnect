import 'package:beninconnect/features/messages/data/datasources/messaging_remote_data_source.dart';
import 'package:beninconnect/features/messages/domain/entities/conversation_summary.dart';
import 'package:beninconnect/features/messages/domain/entities/message.dart';
import 'package:beninconnect/features/messages/domain/entities/outgoing_file.dart';
import 'package:beninconnect/features/messages/domain/repositories/messaging_repository.dart';

class MessagingRepositoryImpl implements MessagingRepository {
  MessagingRepositoryImpl(this._remote);

  final MessagingRemoteDataSource _remote;

  @override
  Future<List<ConversationSummary>> getConversations() async =>
      (await _remote.getConversations())..sort((a, b) => b.lastActivity.compareTo(a.lastActivity));

  @override
  Future<ConversationSummary> getConversation(String id) => _remote.getConversation(id);

  @override
  Future<List<Message>> getMessages(String conversationId) => _remote.getMessages(conversationId);

  @override
  Future<Message> sendMessage(String conversationId, String content, {String? replyToId}) =>
      _remote.send(conversationId, {'content': content, 'replyToId': ?replyToId});

  @override
  Future<Message> sendPost(String conversationId, String postId, {String? content}) =>
      _remote.send(conversationId, {'content': content ?? '', 'postId': postId});

  @override
  Future<Message> sendAttachment(
    String conversationId,
    OutgoingFile file, {
    String? replyToId,
    void Function(double ratio)? onProgress,
  }) =>
      _remote.sendAttachment(conversationId, file, replyToId: replyToId, onProgress: onProgress);

  @override
  Future<String> attachmentUrl(String messageId) => _remote.attachmentUrl(messageId);

  @override
  Future<Message> editMessage(String conversationId, String messageId, String content) =>
      _remote.edit(conversationId, messageId, content);

  @override
  Future<Message> deleteMessage(String conversationId, String messageId) => _remote.delete(conversationId, messageId);

  @override
  Future<Message> react(String conversationId, String messageId, String emoji) =>
      _remote.react(conversationId, messageId, emoji);

  @override
  Future<void> markRead(String conversationId) => _remote.markRead(conversationId);

  @override
  Future<void> deleteConversation(String conversationId) => _remote.deleteConversation(conversationId);

  @override
  Future<String> startConversation(String otherUserId) => _remote.startDirect(otherUserId);

  @override
  Future<String> openSupport() => _remote.openSupport();
}
