import 'package:beninconnect/features/profile/domain/entities/profile_rules.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile_edit/logic/profile_form_field.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile_edit/logic/profile_form_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<ProfileFormField, String> validate({
    String firstName = 'Awa',
    String lastName = 'Houngbo',
    String country = 'France',
    String city = 'Lyon',
    String bio = '',
  }) =>
      ProfileFormValidator.validate(firstName: firstName, lastName: lastName, country: country, city: city, bio: bio);

  test('profil complet : aucune erreur (biographie facultative)', () {
    expect(validate(), isEmpty);
  });

  test('prénom et nom de 2 à 40 caractères', () {
    expect(validate(firstName: 'A').keys, [ProfileFormField.firstName]);
    expect(validate(lastName: 'x' * 41).keys, [ProfileFormField.lastName]);
  });

  test('pays, ville et biographie trop longue', () {
    final errors = validate(country: '', city: ' ', bio: 'b' * (ProfileRules.maxBio + 1));
    expect(errors.keys, containsAll([ProfileFormField.country, ProfileFormField.city, ProfileFormField.bio]));
  });
}
