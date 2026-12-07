import 'package:beninconnect/features/messages/presentation/controllers/member_picker_filter.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/logic/chat_rows.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/logic/conversation_status.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/logic/message_action.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/logic/message_list_patcher.dart';
import 'package:beninconnect/features/messages/presentation/pages/messages/logic/messages_list.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../users/user_fixture.dart';
import '../message_fixture.dart';

void main() {
  test('séparateur à chaque nouveau jour', () {
    final rows = ChatRows.build(
      [
        messageFixture(id: 'a', sentAt: DateTime(2026, 12, 2, 9)),
        messageFixture(id: 'b', sentAt: DateTime(2026, 12, 3, 9)),
        messageFixture(id: 'c', sentAt: DateTime(2026, 12, 3, 11)),
      ],
      now: DateTime(2026, 12, 3, 12),
    );
    expect(rows.whereType<DayRow>().map((r) => r.label), ['Hier', "Aujourd'hui"]);
    expect(rows.whereType<MessageRow>(), hasLength(3));
  });

  test('ajout chronologique, remplacement, accusé de lecture', () {
    final list = [messageFixture(id: 'a', sentAt: DateTime(2026, 12, 3, 9))];
    final added = MessageListPatcher.upsert(list, messageFixture(id: 'b', sentAt: DateTime(2026, 12, 3, 8)));
    expect(added.map((m) => m.id), ['b', 'a']);
    final replaced = MessageListPatcher.upsert(added, messageFixture(id: 'a', content: 'Modifié', sentAt: DateTime(2026, 12, 3, 9)));
    expect(replaced.last.content, 'Modifié');
    expect(MessageListPatcher.markReadBy(replaced, 'other').every((m) => m.isRead), isTrue);
  });

  test('actions de l’appui long', () {
    final now = DateTime(2026, 12, 3, 10, 5);
    expect(MessageAction.availableFor(messageFixture(), me: 'me', locked: false, now: now), MessageAction.values);
    expect(MessageAction.availableFor(messageFixture(senderId: 'x'), me: 'me', locked: false, now: now), [MessageAction.reply]);
    expect(MessageAction.availableFor(messageFixture(senderId: 'x'), me: 'me', locked: true, now: now), isEmpty);
  });

  test('statut de l’en-tête', () {
    expect(ConversationStatus.of(summaryFixture(), typing: true, locked: false).text, "en train d'écrire…");
    expect(ConversationStatus.of(summaryFixture(), typing: true, locked: true).text, 'Lyon, France');
    expect(
      ConversationStatus.of(summaryFixture(other: userFixture(isOfficial: true)), typing: false, locked: false).text,
      contains('Équipe'),
    );
  });

  test('liste : équipe épinglée à part, recherche sans accents', () {
    final items = [
      summaryFixture(id: 's', other: userFixture(id: 'bc', firstName: 'BéninConnect', isOfficial: true)),
      summaryFixture(id: 'k', other: userFixture(id: 'k', firstName: 'Kossi')),
      summaryFixture(id: 'e', other: userFixture(id: 'e', firstName: 'Élodie')),
    ];
    final all = MessagesList.of(items, query: '', me: 'me');
    expect(all.support!.id, 's');
    expect(all.others.map((s) => s.id), ['k', 'e']);
    final search = MessagesList.of(items, query: 'elo', me: 'me');
    expect(search.others.single.id, 'e');
    expect(search.showSupport, isFalse);
  });

  test('membres proposés : ni moi, ni officiels, ni bloqués, sans doublon', () {
    final people = MemberPickerFilter.apply(
      [userFixture(id: 'me'), userFixture(id: 'a'), userFixture(id: 'a'), userFixture(id: 'bc', isOfficial: true), userFixture(id: 'x')],
      query: '',
      me: 'me',
      hidden: {'x'},
    );
    expect(people.map((u) => u.id), ['a']);
  });
}
