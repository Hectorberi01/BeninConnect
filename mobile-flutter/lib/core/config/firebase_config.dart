import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Configuration Firebase (push), fournie au lancement : --dart-define-from-file=config/firebase.json.
/// Sans elle, l'app fonctionne sans notifications push.
abstract final class FirebaseConfig {
  static const _apiKeyAndroid = String.fromEnvironment('FIREBASE_ANDROID_API_KEY');
  static const _appIdAndroid = String.fromEnvironment('FIREBASE_ANDROID_APP_ID');
  static const _apiKeyIos = String.fromEnvironment('FIREBASE_IOS_API_KEY');
  static const _appIdIos = String.fromEnvironment('FIREBASE_IOS_APP_ID');
  static const _iosBundleId = String.fromEnvironment('FIREBASE_IOS_BUNDLE_ID');
  static const _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const _senderId = String.fromEnvironment('FIREBASE_SENDER_ID');

  /// Null si la plateforme n'est pas configurée.
  static FirebaseOptions? get current => switch (defaultTargetPlatform) {
        TargetPlatform.android when _apiKeyAndroid.isNotEmpty && _appIdAndroid.isNotEmpty => const FirebaseOptions(
            apiKey: _apiKeyAndroid,
            appId: _appIdAndroid,
            messagingSenderId: _senderId,
            projectId: _projectId,
          ),
        TargetPlatform.iOS when _apiKeyIos.isNotEmpty && _appIdIos.isNotEmpty => const FirebaseOptions(
            apiKey: _apiKeyIos,
            appId: _appIdIos,
            messagingSenderId: _senderId,
            projectId: _projectId,
            iosBundleId: _iosBundleId,
          ),
        _ => null,
      };

  /// Faux si Firebase n'est pas configuré ou refuse de démarrer.
  static Future<bool> initialize() async {
    final options = current;
    if (options == null) return false;
    try {
      if (Firebase.apps.isEmpty) await Firebase.initializeApp(options: options);
      return true;
    } catch (error) {
      if (kDebugMode) debugPrint('[push] Firebase indisponible : $error');
      return false;
    }
  }
}
