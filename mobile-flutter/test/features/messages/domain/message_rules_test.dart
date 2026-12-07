import 'package:beninconnect/features/messages/domain/entities/message_attachment.dart';
import 'package:beninconnect/features/messages/domain/rules/message_preview.dart';
import 'package:beninconnect/features/messages/domain/rules/message_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../message_fixture.dart';

void main() {
  final sent = DateTime(2026, 12, 3, 10);
  const audio = MessageAttachment(kind: AttachmentKind.audio, fileName: 'v.m4a', contentType: 'audio/mp4', size: 1);

  group('MessageRules.canEdit', () {
    test('mon message texte pendant 15 minutes', () {
      final m = messageFixture(sentAt: sent);
      expect(MessageRules.canEdit(m, 'me', now: sent.add(const Duration(minutes: 14))), isTrue);
      expect(MessageRules.canEdit(m, 'me', now: sent.add(const Duration(minutes: 16))), isFalse);
    });

    test('ni les messages des autres, ni les pièces jointes, ni les supprimés', () {
      expect(MessageRules.canEdit(messageFixture(senderId: 'other'), 'me', now: sent), isFalse);
      expect(MessageRules.canEdit(messageFixture(attachment: audio), 'me', now: sent), isFalse);
      expect(MessageRules.canEdit(messageFixture(isDeleted: true), 'me', now: sent), isFalse);
    });
  });

  group('MessagePreview', () {
    test('texte, supprimé, vocal, publication', () {
      expect(MessagePreview.of(messageFixture(content: 'Salut')), 'Salut');
      expect(MessagePreview.of(messageFixture(isDeleted: true)), 'Message supprimé');
      expect(MessagePreview.of(messageFixture(content: '', attachment: audio)), '🎤 Message vocal');
      expect(MessagePreview.of(messageFixture(content: '', sharedPostId: 'p1')), '📰 Publication partagée');
    });

    test('« Vous : » devant mes messages', () {
      expect(MessagePreview.ofSummary(summaryFixture(lastMessage: messageFixture()), 'me'), 'Vous : Bonjour');
      expect(MessagePreview.ofSummary(summaryFixture(lastMessage: messageFixture(senderId: 'x')), 'me'), 'Bonjour');
      expect(MessagePreview.ofSummary(summaryFixture(), 'me'), 'Nouvelle conversation');
    });
  });
}
