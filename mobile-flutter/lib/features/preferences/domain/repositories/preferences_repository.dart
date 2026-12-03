import 'package:beninconnect/features/preferences/domain/entities/app_preferences.dart';

/// Lecture et enregistrement des préférences locales.
abstract interface class PreferencesRepository {
  AppPreferences load();

  Future<void> save(AppPreferences preferences);
}
