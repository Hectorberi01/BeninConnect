import 'package:beninconnect/app/router/app_redirect.dart';
import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/app/router/router_refresh_listenable.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/auth/presentation/pages/forgot_password/forgot_password_page.dart';
import 'package:beninconnect/features/auth/presentation/pages/login/login_page.dart';
import 'package:beninconnect/features/auth/presentation/pages/register/register_page.dart';
import 'package:beninconnect/features/auth/presentation/pages/verify_email/verify_email_page.dart';
import 'package:beninconnect/features/communities/presentation/pages/communities/communities_page.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_detail/community_detail_page.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_members/community_members_page.dart';
import 'package:beninconnect/features/feed/presentation/pages/home/home_page.dart';
import 'package:beninconnect/features/messages/presentation/pages/messages/messages_page.dart';
import 'package:beninconnect/features/onboarding/presentation/pages/onboarding/onboarding_page.dart';
import 'package:beninconnect/features/preferences/presentation/controllers/preferences_controller.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/profile_page.dart';
import 'package:beninconnect/features/shell/presentation/pages/main_shell/main_shell_page.dart';
import 'package:beninconnect/features/splash/presentation/pages/splash/splash_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = RouterRefreshListenable();
  ref.listen(sessionControllerProvider, (_, _) => refresh.refresh());

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) => AppRedirect.resolve(
      session: ref.read(sessionControllerProvider),
      onboardingCompleted: ref.read(preferencesControllerProvider).onboardingCompleted,
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashPage()),
      GoRoute(path: AppRoutes.onboarding, builder: (_, _) => const OnboardingPage()),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, state) => LoginPage(initialEmail: _email(state)),
      ),
      GoRoute(path: AppRoutes.register, builder: (_, _) => const RegisterPage()),
      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (_, state) => VerifyEmailPage(email: _email(state)),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, state) => ForgotPasswordPage(initialEmail: _email(state)),
      ),
      GoRoute(
        path: AppRoutes.communityPattern,
        builder: (_, state) => CommunityDetailPage(communityId: _id(state)),
        routes: [
          GoRoute(
            path: AppRoutes.communityMembersSegment,
            builder: (_, state) => CommunityMembersPage(communityId: _id(state)),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MainShellPage(shell: shell),
        branches: [
          _branch(AppRoutes.home, const HomePage()),
          _branch(AppRoutes.communities, const CommunitiesPage()),
          _branch(AppRoutes.messages, const MessagesPage()),
          _branch(AppRoutes.profile, const ProfilePage()),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

String _id(GoRouterState state) => state.pathParameters['id']!;

String _email(GoRouterState state) => state.uri.queryParameters['email'] ?? '';

StatefulShellBranch _branch(String path, Widget page) => StatefulShellBranch(
      routes: [GoRoute(path: path, builder: (_, _) => page)],
    );
