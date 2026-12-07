import 'package:beninconnect/features/posts/domain/social_text/mention_editing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const ada = (id: 'u1', displayName: 'Ada Kossou');

  test('détecte la mention en cours avant le curseur', () {
    final query = MentionEditing.queryAt('Bravo @Ad', 9);
    expect(query?.query, 'Ad');
    expect(query?.start, 6);
  });

  test('pas de mention dans une adresse email', () {
    expect(MentionEditing.queryAt('ada@kossou', 10), isNull);
  });

  test('remplace la saisie par « @Prénom Nom »', () {
    final result = MentionEditing.insert('Bravo @Ad et merci', 9, ada);
    expect(result.text, 'Bravo @Ada Kossou  et merci');
    expect(result.cursor, 18);
  });

  test('garde seulement les mentions encore présentes', () {
    const other = (id: 'u2', displayName: 'Koffi Ahoyo');
    expect(MentionEditing.keptIds('Merci @Ada Kossou', [ada, other]), ['u1']);
  });
}
