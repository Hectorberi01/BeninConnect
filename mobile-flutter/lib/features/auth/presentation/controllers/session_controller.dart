import 'package:beninconnect/core/network/network_providers.dart';
import 'package:beninconnect/core/session/sign_out_hooks.dart';
import 'package:beninconnect/features/auth/di/auth_providers.dart';
import 'package:beninconnect/features/auth/domain/entities/auth_session.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_state.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final sessionControllerProvider =
    NotifierProvider<SessionController, SessionState>(SessionController.new);

/// Membre connecté ; null pendant la redirection qui suit une déconnexion.
final currentUserProvider = Provider<User?>(
  (ref) => ref.watch(sessionControllerProvider.select((s) => s.user)),
);

/// Session de l'application : ouverture, restauration, fermeture.
class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() {
    // 401 reçu avec un jeton : retour à la connexion.
    final subscription = ref.watch(sessionExpiredEventsProvider).stream.listen((_) => signOut());
    ref.onDispose(subscription.cancel);
    return const SessionUnknown();
  }

  Future<void> start(AuthSession session, {required bool remember}) async {
    await ref.read(saveSessionProvider)(session, remember: remember);
    state = SessionSignedIn(session.user);
  }

  /// Restaure la session mémorisée (« Rester connecté »).
  Future<void> restore() async {
    final session = await ref.read(restoreSessionProvider)();
    state = session == null ? const SessionSignedOut() : SessionSignedIn(session.user);
  }

  /// Profil modifié : mis à jour partout où il est affiché.
  Future<void> replaceUser(User user) async {
    if (state is! SessionSignedIn) return;
    state = SessionSignedIn(user);
    await ref.read(updateCachedUserProvider)(user);
  }

  void markSignedOut() => state = const SessionSignedOut();

  Future<void> signOut() async {
    if (state is SessionSignedOut) return;
    await ref.read(signOutHooksProvider).runAll();
    await ref.read(clearSessionProvider)();
    state = const SessionSignedOut();
  }
}
