import 'package:beninconnect/features/preferences/data/models/app_preferences_model.dart';
import 'package:beninconnect/features/preferences/domain/entities/app_preferences.dart';
import 'package:beninconnect/features/preferences/domain/entities/notification_preferences.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('thème et notifications conservés', () {
    const prefs = AppPreferences(
      theme: ThemePreference.dark,
      notifications: NotificationPreferences(messages: false),
    );
    final restored = AppPreferencesModel.fromJson(AppPreferencesModel.toJson(prefs));
    expect(restored.theme, ThemePreference.dark);
    expect(restored.notifications.messages, isFalse);
    expect(restored.notifications.social, isTrue);
  });

  test('anciennes préférences sans notifications : tout activé', () {
    final restored = AppPreferencesModel.fromJson(const {'theme': 'light'});
    expect(restored.notifications.events, isTrue);
  });
}
