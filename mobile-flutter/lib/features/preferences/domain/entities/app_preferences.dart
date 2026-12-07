import 'package:beninconnect/features/preferences/domain/entities/notification_preferences.dart';

/// Choix du thème par l'utilisateur.
enum ThemePreference { light, dark, system }

/// Préférences locales de l'application.
class AppPreferences {
  const AppPreferences({
    this.theme = ThemePreference.light,
    this.onboardingCompleted = false,
    this.rememberMe = true,
    this.notifications = const NotificationPreferences(),
  });

  final ThemePreference theme;
  final bool onboardingCompleted;
  final bool rememberMe;

  final NotificationPreferences notifications;

  AppPreferences copyWith({
    ThemePreference? theme,
    bool? onboardingCompleted,
    bool? rememberMe,
    NotificationPreferences? notifications,
  }) {
    return AppPreferences(
      theme: theme ?? this.theme,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      rememberMe: rememberMe ?? this.rememberMe,
      notifications: notifications ?? this.notifications,
    );
  }
}
