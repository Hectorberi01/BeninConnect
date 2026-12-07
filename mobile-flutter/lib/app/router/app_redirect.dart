import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_state.dart';

/// Redirections selon la session : démarrage, zone publique, zone connectée.
abstract final class AppRedirect {
  /// pending : lien universel ouvert avant la connexion, repris à l'arrivée dans la zone connectée.
  static String? resolve({
    required SessionState session,
    required bool onboardingCompleted,
    required String location,
    String? pending,
  }) {
    final atSplash = location == AppRoutes.splash;
    final isPublic = AppRoutes.public.contains(location);
    return switch (session) {
      SessionUnknown() => atSplash ? null : AppRoutes.splash,
      SessionSignedOut() => isPublic
          ? null
          : onboardingCompleted
              ? AppRoutes.login
              : AppRoutes.onboarding,
      SessionSignedIn() => isPublic || atSplash ? (pending ?? AppRoutes.home) : null,
    };
  }

  /// Lien universel reçu sans session : à garder pour après la connexion.
  static bool shouldKeep(SessionState session, String location) =>
      session is! SessionSignedIn && AppRoutes.isDeepLink(location);
}
