import 'package:beninconnect/features/profile/data/models/profile_update_model.dart';
import 'package:beninconnect/features/profile/domain/entities/profile_update.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../users/user_fixture.dart';

void main() {
  test('profil actuel : images inchangées (null)', () {
    final json = ProfileUpdateModel.toJson(ProfileUpdate.of(userFixture(avatarImage: 'uploads/a.jpg')));
    expect(json['firstName'], 'Awa');
    expect(json['interests'], ['Musique']);
    expect(json['avatarImage'], isNull);
    expect(json['coverImage'], isNull);
  });

  test('changement direct de la couverture ; chaîne vide pour retirer', () {
    final update = ProfileUpdate.of(userFixture()).withImages(coverImage: 'uploads/c.jpg');
    expect(ProfileUpdateModel.toJson(update)['coverImage'], 'uploads/c.jpg');
    expect(ProfileUpdateModel.toJson(update.withImages(avatarImage: ''))['avatarImage'], '');
  });
}
