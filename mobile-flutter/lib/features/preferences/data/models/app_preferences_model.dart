import 'package:beninconnect/features/preferences/domain/entities/app_preferences.dart';
import 'package:beninconnect/features/preferences/domain/entities/notification_preferences.dart';

/// Sérialisation JSON des préférences.
abstract final class AppPreferencesModel {
  static AppPreferences fromJson(Map<String, Object?> json) {
    const defaults = AppPreferences();
    return AppPreferences(
      theme: ThemePreference.values.asNameMap()[json['theme']] ?? defaults.theme,
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? defaults.onboardingCompleted,
      rememberMe: json['rememberMe'] as bool? ?? defaults.rememberMe,
      notifications: NotificationPreferences(
        social: json['notifySocial'] as bool? ?? true,
        communities: json['notifyCommunities'] as bool? ?? true,
        messages: json['notifyMessages'] as bool? ?? true,
        events: json['notifyEvents'] as bool? ?? true,
      ),
    );
  }

  static Map<String, Object?> toJson(AppPreferences preferences) => {
        'theme': preferences.theme.name,
        'onboardingCompleted': preferences.onboardingCompleted,
        'rememberMe': preferences.rememberMe,
        'notifySocial': preferences.notifications.social,
        'notifyCommunities': preferences.notifications.communities,
        'notifyMessages': preferences.notifications.messages,
        'notifyEvents': preferences.notifications.events,
      };
}
