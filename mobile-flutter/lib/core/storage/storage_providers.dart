import 'package:beninconnect/core/storage/local_key_value_store.dart';
import 'package:beninconnect/core/storage/secure_key_value_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fourni au démarrage (bootstrap), une fois SharedPreferences chargé.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Surcharger dans bootstrap().'),
);

final localKeyValueStoreProvider = Provider<LocalKeyValueStore>(
  (ref) => LocalKeyValueStore(ref.watch(sharedPreferencesProvider)),
);

final secureKeyValueStoreProvider = Provider<SecureKeyValueStore>(
  (ref) => SecureKeyValueStore(),
);
