import 'package:shared_preferences/shared_preferences.dart';

/// Stockage local non sensible (préférences, cache). Aucun secret ici.
class LocalKeyValueStore {
  LocalKeyValueStore(this._preferences);

  final SharedPreferences _preferences;

  String? readString(String key) => _preferences.getString(key);

  Future<void> writeString(String key, String value) =>
      _preferences.setString(key, value);

  Future<void> remove(String key) => _preferences.remove(key);
}
