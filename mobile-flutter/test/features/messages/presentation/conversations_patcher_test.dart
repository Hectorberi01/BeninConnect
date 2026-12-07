import 'package:beninconnect/features/messages/domain/entities/chat_event.dart';
import 'package:beninconnect/features/messages/presentation/controllers/conversations_patcher.dart';
import 'package:flutter_test/flutter_test.dart';

import '../message_fixture.dart';

void main() {
  final items = [summaryFixture(id: 'a'), summaryFixture(id: 'b', unread: 1)];

  test('nouveau message reçu : en tête et non lu', () {
    final result = ConversationsPatcher.apply(
      items,
      MessageCreated(messageFixture(id: 'm9', conversationId: 'b', senderId: 'other')),
      me: 'me',
    )!;
    expect(result.first.id, 'b');
    expect(result.first.unreadCount, 2);
    expect(result.first.lastMessage!.id, 'm9');
  });

  test('discussion ouverte ou mon message : pas de non lu', () {
    final open = ConversationsPatcher.apply(
      items,
      MessageCreated(messageFixture(conversationId: 'a', senderId: 'other')),
      me: 'me',
      openConversationId: 'a',
    )!;
    expect(open.first.unreadCount, 0);
    final mine = ConversationsPatcher.apply(items, MessageCreated(messageFixture(conversationId: 'a')), me: 'me')!;
    expect(mine.first.unreadCount, 0);
  });

  test('discussion inconnue ou reconnexion : rechargement', () {
    expect(ConversationsPatcher.apply(items, MessageCreated(messageFixture(conversationId: 'z')), me: 'me'), isNull);
    expect(ConversationsPatcher.apply(items, const RealtimeReconnected(), me: 'me'), isNull);
  });

  test('lue par moi : compteur à zéro', () {
    final result = ConversationsPatcher.apply(items, const ConversationRead('b', 'me'), me: 'me')!;
    expect(result[1].unreadCount, 0);
  });
}
