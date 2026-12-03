/// Choix du thème par l'utilisateur.
enum ThemePreference { light, dark, system }

/// Préférences locales de l'application.
class AppPreferences {
  const AppPreferences({
    this.theme = ThemePreference.light,
    this.onboardingCompleted = false,
    this.rememberMe = true,
    this.homeIntroSeen = false,
  });

  final ThemePreference theme;
  final bool onboardingCompleted;
  final bool rememberMe;

  /// Bannière d'accueil réduite après la première visite.
  final bool homeIntroSeen;

  AppPreferences copyWith({
    ThemePreference? theme,
    bool? onboardingCompleted,
    bool? rememberMe,
    bool? homeIntroSeen,
  }) {
    return AppPreferences(
      theme: theme ?? this.theme,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      rememberMe: rememberMe ?? this.rememberMe,
      homeIntroSeen: homeIntroSeen ?? this.homeIntroSeen,
    );
  }
}
