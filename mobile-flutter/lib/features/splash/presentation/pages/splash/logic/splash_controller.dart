import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/preferences/presentation/controllers/preferences_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final splashControllerProvider =
    NotifierProvider.autoDispose<SplashController, bool>(SplashController.new);

/// Démarrage : restaure la session mémorisée ou ferme la session.
/// Le routeur redirige ensuite vers l'onboarding, la connexion ou l'accueil.
class SplashController extends Notifier<bool> {
  static const minimumDisplay = Duration(milliseconds: 900);

  @override
  bool build() => false;

  Future<void> start() async {
    if (state) return;
    state = true;
    final session = ref.read(sessionControllerProvider.notifier);
    await Future<void>.delayed(minimumDisplay);
    if (!ref.mounted) return;
    final preferences = ref.read(preferencesControllerProvider);
    if (preferences.onboardingCompleted && preferences.rememberMe) {
      await session.restore();
    } else {
      session.markSignedOut();
    }
  }
}
