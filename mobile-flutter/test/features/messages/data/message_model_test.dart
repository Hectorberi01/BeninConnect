import 'package:beninconnect/features/messages/data/datasources/realtime/hub_frame.dart';
import 'package:beninconnect/features/messages/data/models/message_model.dart';
import 'package:beninconnect/features/messages/data/repositories/chat_realtime_repository_impl.dart';
import 'package:beninconnect/features/messages/domain/entities/chat_event.dart';
import 'package:beninconnect/features/messages/domain/entities/message_attachment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const json = {
    'id': 'm1',
    'conversationId': 'c1',
    'senderId': 'u1',
    'content': '',
    'sentAt': '2026-12-03T10:00:00Z',
    'isRead': true,
    'isSimulated': false,
    'reactions': [
      {'userId': 'u2', 'emoji': '❤️'},
    ],
    'attachment': {'kind': 'Audio', 'fileName': 'vocal.m4a', 'contentType': 'audio/mp4', 'size': 2048, 'durationMs': 4200},
    'replyTo': {'id': 'm0', 'senderId': 'u2', 'excerpt': 'Salut', 'isDeleted': false, 'kind': null},
  };

  test('message avec pièce jointe, réaction et citation', () {
    final m = MessageModel.fromJson(json);
    expect(m.attachment!.kind, AttachmentKind.audio);
    expect(m.attachment!.durationMs, 4200);
    expect(m.reactions.single.emoji, '❤️');
    expect(m.replyTo!.excerpt, 'Salut');
    expect(m.isRead, isTrue);
  });

  test('événements temps réel', () {
    expect(ChatRealtimeRepositoryImpl.toEvent(const InvocationFrame('messageCreated', [json])), isA<MessageCreated>());
    expect(
      ChatRealtimeRepositoryImpl.toEvent(const InvocationFrame('conversationRead', ['c1', 'u2'])),
      isA<ConversationRead>().having((e) => e.readerId, 'readerId', 'u2'),
    );
    expect(ChatRealtimeRepositoryImpl.toEvent(const InvocationFrame('typing', ['c1', 'u2'])), isA<TypingStarted>());
    expect(ChatRealtimeRepositoryImpl.toEvent(const InvocationFrame('inconnu', [])), isNull);
    expect(ChatRealtimeRepositoryImpl.toEvent(const InvocationFrame('messageCreated', ['mauvais'])), isNull);
  });
}
