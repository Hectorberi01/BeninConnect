import 'package:beninconnect/core/utils/form_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('email', () {
    test('obligatoire', () => expect(FormValidators.email('  '), "L'adresse email est obligatoire."));
    test('format', () => expect(FormValidators.email('ada@'), "L'adresse email n'est pas valide."));
    test('valide', () => expect(FormValidators.email(' ada@example.com '), isNull));
  });

  group('mot de passe', () {
    test('8 caractères minimum', () {
      expect(FormValidators.password('abc1'), 'Le mot de passe doit contenir au moins 8 caractères.');
    });
    test('lettres et chiffre', () {
      expect(
        FormValidators.password('abcdefgh'),
        'Le mot de passe doit contenir des lettres et au moins un chiffre.',
      );
    });
    test('lettres accentuées acceptées', () => expect(FormValidators.password('éléphant1'), isNull));
  });

  test('longueur du prénom', () {
    expect(FormValidators.length('A', 'Le prénom', 2, 40), 'Le prénom doit contenir au moins 2 caractères.');
    expect(FormValidators.length('Ada', 'Le prénom', 2, 40), isNull);
  });

  test('code à 6 chiffres', () {
    expect(FormValidators.verificationCode('12345'), 'Le code contient 6 chiffres.');
    expect(FormValidators.verificationCode('123456'), isNull);
  });
}
