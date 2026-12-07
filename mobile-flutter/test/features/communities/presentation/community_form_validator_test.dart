import 'package:beninconnect/features/communities/presentation/pages/community_create/logic/community_form_field.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_create/logic/community_form_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<CommunityFormField, String> validate({
    String name = 'Béninois de Lyon',
    String description = 'Entraide et sorties entre Béninois de Lyon.',
    String? category = 'culture',
    String country = 'France',
    String city = 'Lyon',
  }) =>
      CommunityFormValidator.validate(
        name: name,
        description: description,
        category: category,
        country: country,
        city: city,
      );

  test('formulaire complet : aucune erreur', () {
    expect(validate(), isEmpty);
  });

  test('signale chaque champ invalide', () {
    final errors = validate(name: 'ab', description: 'court', category: null, country: '', city: ' ');
    expect(errors.keys, containsAll(CommunityFormField.values));
  });

  test('nom trop long', () {
    final errors = validate(name: 'a' * (CommunityFormValidator.maxName + 1));
    expect(errors.keys, [CommunityFormField.name]);
  });
}
