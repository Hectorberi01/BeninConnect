import 'package:beninconnect/features/preferences/domain/entities/app_preferences.dart';

/// Sérialisation JSON des préférences.
abstract final class AppPreferencesModel {
  static AppPreferences fromJson(Map<String, Object?> json) {
    const defaults = AppPreferences();
    return AppPreferences(
      theme: ThemePreference.values.asNameMap()[json['theme']] ?? defaults.theme,
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? defaults.onboardingCompleted,
      rememberMe: json['rememberMe'] as bool? ?? defaults.rememberMe,
      homeIntroSeen: json['homeIntroSeen'] as bool? ?? defaults.homeIntroSeen,
    );
  }

  static Map<String, Object?> toJson(AppPreferences preferences) => {
        'theme': preferences.theme.name,
        'onboardingCompleted': preferences.onboardingCompleted,
        'rememberMe': preferences.rememberMe,
        'homeIntroSeen': preferences.homeIntroSeen,
      };
}
