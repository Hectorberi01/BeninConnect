import 'package:beninconnect/features/account/data/models/privacy_settings_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('aller-retour JSON', () {
    final settings = PrivacySettingsModel.fromJson(const {
      'privateProfile': true,
      'showCity': false,
      'allowMessages': true,
    });
    expect(settings.privateProfile, isTrue);
    expect(settings.showCity, isFalse);
    expect(PrivacySettingsModel.toJson(settings.copyWith(allowMessages: false)), {
      'privateProfile': true,
      'showCity': false,
      'allowMessages': false,
    });
  });

  test('valeurs par défaut si un champ manque', () {
    final settings = PrivacySettingsModel.fromJson(const {});
    expect(settings.privateProfile, isFalse);
    expect(settings.showCity, isTrue);
    expect(settings.allowMessages, isTrue);
  });
}
