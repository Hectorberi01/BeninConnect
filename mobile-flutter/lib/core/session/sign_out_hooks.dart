import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tâches à faire AVANT d'effacer le jeton de session (appels authentifiés : désinscription du push…).
class SignOutHooks {
  final _hooks = <Future<void> Function()>[];

  void add(Future<void> Function() hook) => _hooks.add(hook);

  void remove(Future<void> Function() hook) => _hooks.remove(hook);

  /// Une tâche en échec ne bloque pas la déconnexion.
  Future<void> runAll() async {
    for (final hook in [..._hooks]) {
      try {
        await hook().timeout(const Duration(seconds: 5));
      } catch (error) {
        if (kDebugMode) debugPrint('[déconnexion] tâche en échec : $error');
      }
    }
  }
}

final signOutHooksProvider = Provider<SignOutHooks>((ref) => SignOutHooks());
