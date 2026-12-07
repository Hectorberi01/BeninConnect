import 'package:beninconnect/core/network/api_endpoint.dart';
import 'package:beninconnect/core/network/api_client.dart';
import 'package:beninconnect/features/messages/data/models/conversation_summary_model.dart';
import 'package:beninconnect/features/messages/data/models/message_model.dart';
import 'package:beninconnect/features/messages/domain/entities/conversation_summary.dart';
import 'package:beninconnect/features/messages/domain/entities/message.dart';
import 'package:beninconnect/features/messages/domain/entities/outgoing_file.dart';
import 'package:dio/dio.dart';

/// Appels HTTP de la messagerie.
class MessagingRemoteDataSource {
  MessagingRemoteDataSource(this._api);

  final ApiClient _api;

  /// Jusqu'à 20 Mo sur réseau mobile.
  static const _attachmentTimeout = Duration(minutes: 2);

  Future<List<ConversationSummary>> getConversations() async => (await _api.get('api/conversations') as List<Object?>)
      .cast<Map<String, Object?>>()
      .map(ConversationSummaryModel.fromJson)
      .toList();

  Future<ConversationSummary> getConversation(String id) async =>
      ConversationSummaryModel.fromJson(await _api.get('api/conversations/$id') as Map<String, Object?>);

  Future<List<Message>> getMessages(String id) async => (await _api.get('api/conversations/$id/messages') as List<Object?>)
      .cast<Map<String, Object?>>()
      .map(MessageModel.fromJson)
      .toList();

  Future<Message> send(String id, Map<String, Object?> body) async =>
      _message(await _api.post('api/conversations/$id/messages', body: body));

  Future<Message> sendAttachment(
    String id,
    OutgoingFile file, {
    String? replyToId,
    void Function(double ratio)? onProgress,
  }) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path, filename: file.name, contentType: DioMediaType.parse(file.mimeType)),
      'durationMs': ?file.durationMs?.toString(),
      'replyToId': ?replyToId,
    });
    return _message(
      await _api.upload('api/conversations/$id/attachments', form, timeout: _attachmentTimeout, onProgress: onProgress),
    );
  }

  Future<String> attachmentUrl(String messageId) async {
    final json = await _api.get('api/messages/$messageId/attachment-link') as Map<String, Object?>;
    return '${ApiEndpoint.instance.baseUrl}/${json['url']}';
  }

  Future<Message> edit(String id, String messageId, String content) async =>
      _message(await _api.put('api/conversations/$id/messages/$messageId', body: {'content': content}));

  Future<Message> delete(String id, String messageId) async =>
      _message(await _api.delete('api/conversations/$id/messages/$messageId'));

  Future<Message> react(String id, String messageId, String emoji) async =>
      _message(await _api.post('api/conversations/$id/messages/$messageId/reactions', body: {'emoji': emoji}));

  Future<void> markRead(String id) => _api.post('api/conversations/$id/read');

  Future<void> deleteConversation(String id) => _api.delete('api/conversations/$id');

  Future<String> startDirect(String otherUserId) async =>
      _id(await _api.post('api/conversations/direct', body: {'otherUserId': otherUserId}));

  Future<String> openSupport() async => _id(await _api.post('api/conversations/support'));

  Message _message(Object? json) => MessageModel.fromJson(json! as Map<String, Object?>);

  String _id(Object? json) => (json! as Map<String, Object?>)['id']! as String;
}
