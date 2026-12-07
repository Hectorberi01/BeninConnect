import 'package:beninconnect/app/router/app_redirect.dart';
import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_state.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final user = User(
    id: 'u1',
    firstName: 'Ada',
    lastName: 'Kossou',
    email: 'ada@example.com',
    profession: '',
    country: 'France',
    city: 'Lyon',
    originCity: '',
    bio: '',
    interests: const [],
    avatarColor: '#087F5B',
    avatarImage: null,
    coverImage: null,
    joinedAt: DateTime(2026),
    isEmailVerified: true,
    isOfficial: false,
  );

  String? resolve(SessionState session, String location, {bool onboarding = true}) =>
      AppRedirect.resolve(session: session, onboardingCompleted: onboarding, location: location);

  group('session inconnue', () {
    test('reste sur le démarrage', () {
      expect(resolve(const SessionUnknown(), AppRoutes.splash), isNull);
    });

    test('ramène au démarrage depuis un autre écran', () {
      expect(resolve(const SessionUnknown(), AppRoutes.home), AppRoutes.splash);
    });
  });

  group('déconnecté', () {
    test("va à l'onboarding s'il n'est pas terminé", () {
      expect(resolve(const SessionSignedOut(), AppRoutes.splash, onboarding: false), AppRoutes.onboarding);
    });

    test('va à la connexion après l\'onboarding', () {
      expect(resolve(const SessionSignedOut(), AppRoutes.splash), AppRoutes.login);
    });

    test('accède aux écrans publics', () {
      expect(resolve(const SessionSignedOut(), AppRoutes.register), isNull);
      expect(resolve(const SessionSignedOut(), AppRoutes.forgotPassword), isNull);
    });

    test('ne peut pas ouvrir la zone connectée', () {
      expect(resolve(const SessionSignedOut(), AppRoutes.home), AppRoutes.login);
    });
  });

  group('connecté', () {
    test("quitte les écrans publics pour l'accueil", () {
      expect(resolve(SessionSignedIn(user), AppRoutes.login), AppRoutes.home);
      expect(resolve(SessionSignedIn(user), AppRoutes.splash), AppRoutes.home);
    });

    test('navigue librement dans la zone connectée', () {
      expect(resolve(SessionSignedIn(user), AppRoutes.profile), isNull);
    });
  });

  group('liens universels', () {
    test('gardé sans session, pas dans la zone connectée', () {
      expect(AppRedirect.shouldKeep(const SessionUnknown(), '/post/p1'), isTrue);
      expect(AppRedirect.shouldKeep(const SessionSignedOut(), '/events/e1'), isTrue);
      expect(AppRedirect.shouldKeep(const SessionSignedOut(), AppRoutes.settings), isFalse);
      expect(AppRedirect.shouldKeep(SessionSignedIn(user), '/post/p1'), isFalse);
    });

    test('repris après la connexion', () {
      expect(
        AppRedirect.resolve(
          session: SessionSignedIn(user),
          onboardingCompleted: true,
          location: AppRoutes.splash,
          pending: '/post/p1',
        ),
        '/post/p1',
      );
    });
  });
}
