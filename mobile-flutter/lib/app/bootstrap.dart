import 'package:beninconnect/core/config/firebase_config.dart';
import 'package:beninconnect/core/storage/storage_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Initialisations avant le premier écran.
Future<ProviderContainer> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  // Push : sans configuration Firebase, l'app fonctionne sans notifications push.
  await FirebaseConfig.initialize();
  return ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
  );
}
