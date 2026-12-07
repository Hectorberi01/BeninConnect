import 'package:beninconnect/shared/models/reaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const reactions = [
    Reaction(userId: 'a', emoji: '❤️'),
    Reaction(userId: 'b', emoji: '😂'),
    Reaction(userId: 'me', emoji: '❤️'),
  ];

  test('regroupe par emoji dans l\'ordre d\'apparition', () {
    final groups = Reactions.group(reactions, 'me');
    expect(groups.map((g) => (g.emoji, g.count, g.mine)), [('❤️', 2, true), ('😂', 1, false)]);
  });

  test('même emoji : retire ma réaction', () {
    expect(Reactions.mineOf(Reactions.toggle(reactions, 'me', '❤️'), 'me'), isNull);
  });

  test('autre emoji : remplace ma réaction', () {
    final updated = Reactions.toggle(reactions, 'me', '🙏');
    expect(Reactions.mineOf(updated, 'me'), '🙏');
    expect(updated.length, 3);
  });

  test('première réaction : ajoutée', () {
    expect(Reactions.toggle(const [], 'me', '👍').single.emoji, '👍');
  });
}
