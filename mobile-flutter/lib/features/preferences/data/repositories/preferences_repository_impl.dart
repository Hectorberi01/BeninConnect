import 'dart:convert';

import 'package:beninconnect/core/storage/local_key_value_store.dart';
import 'package:beninconnect/features/preferences/data/models/app_preferences_model.dart';
import 'package:beninconnect/features/preferences/domain/entities/app_preferences.dart';
import 'package:beninconnect/features/preferences/domain/repositories/preferences_repository.dart';

class PreferencesRepositoryImpl implements PreferencesRepository {
  PreferencesRepositoryImpl(this._store);

  static const _key = 'beninconnect.preferences';

  final LocalKeyValueStore _store;

  @override
  AppPreferences load() {
    final raw = _store.readString(_key);
    if (raw == null) return const AppPreferences();
    try {
      return AppPreferencesModel.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } catch (_) {
      return const AppPreferences();
    }
  }

  @override
  Future<void> save(AppPreferences preferences) =>
      _store.writeString(_key, jsonEncode(AppPreferencesModel.toJson(preferences)));
}
