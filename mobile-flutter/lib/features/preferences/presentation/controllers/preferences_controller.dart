import 'package:beninconnect/features/preferences/di/preferences_providers.dart';
import 'package:beninconnect/features/preferences/domain/entities/app_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final preferencesControllerProvider =
    NotifierProvider<PreferencesController, AppPreferences>(PreferencesController.new);

/// Préférences de l'application, lues au démarrage et enregistrées à chaque modification.
class PreferencesController extends Notifier<AppPreferences> {
  @override
  AppPreferences build() => ref.watch(preferencesRepositoryProvider).load();

  Future<void> update(AppPreferences Function(AppPreferences current) change) {
    state = change(state);
    return ref.read(preferencesRepositoryProvider).save(state);
  }

  Future<void> completeOnboarding() =>
      update((p) => p.copyWith(onboardingCompleted: true));

  Future<void> setRememberMe(bool value) =>
      update((p) => p.copyWith(rememberMe: value));

  Future<void> markHomeIntroSeen() =>
      update((p) => p.copyWith(homeIntroSeen: true));
}

/// Mode de thème Material correspondant à la préférence.
final themeModeProvider = Provider<ThemeMode>((ref) {
  final theme = ref.watch(preferencesControllerProvider.select((p) => p.theme));
  return switch (theme) {
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
    ThemePreference.system => ThemeMode.system,
  };
});
