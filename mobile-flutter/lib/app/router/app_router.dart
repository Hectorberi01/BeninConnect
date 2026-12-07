import 'package:beninconnect/app/router/app_redirect.dart';
import 'package:beninconnect/features/account/presentation/pages/blocked_users/blocked_users_page.dart';
import 'package:beninconnect/features/account/presentation/pages/delete_account/delete_account_page.dart';
import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/app/router/router_refresh_listenable.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/auth/presentation/pages/forgot_password/forgot_password_page.dart';
import 'package:beninconnect/features/auth/presentation/pages/login/login_page.dart';
import 'package:beninconnect/features/auth/presentation/pages/register/register_page.dart';
import 'package:beninconnect/features/auth/presentation/pages/verify_email/verify_email_page.dart';
import 'package:beninconnect/features/communities/presentation/pages/communities/communities_page.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_create/community_create_page.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_detail/community_detail_page.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_members/community_members_page.dart';
import 'package:beninconnect/features/events/presentation/pages/event_create/event_create_page.dart';
import 'package:beninconnect/features/events/presentation/pages/event_detail/event_detail_page.dart';
import 'package:beninconnect/features/events/presentation/pages/events/events_page.dart';
import 'package:beninconnect/features/feed/presentation/pages/home/home_page.dart';
import 'package:beninconnect/features/jobs/presentation/pages/job_detail/job_detail_page.dart';
import 'package:beninconnect/features/search/presentation/pages/search/search_page.dart';
import 'package:beninconnect/features/services/presentation/pages/offering_form/offering_form_page.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_detail/provider_detail_page.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_profile/provider_profile_page.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_space/provider_space_page.dart';
import 'package:beninconnect/features/services/presentation/pages/service_favorites/service_favorites_page.dart';
import 'package:beninconnect/features/services/presentation/pages/service_quote/service_quote_page.dart';
import 'package:beninconnect/features/services/presentation/pages/service_requests/service_requests_page.dart';
import 'package:beninconnect/features/services/presentation/pages/service_review/service_review_page.dart';
import 'package:beninconnect/features/services/presentation/pages/service_search/service_search_page.dart';
import 'package:beninconnect/features/services/presentation/pages/services/services_page.dart';
import 'package:beninconnect/features/voyages/presentation/pages/booking_deliver/booking_deliver_page.dart';
import 'package:beninconnect/features/voyages/presentation/pages/route_alerts/route_alerts_page.dart';
import 'package:beninconnect/features/voyages/presentation/pages/trip_book/trip_book_page.dart';
import 'package:beninconnect/features/voyages/presentation/pages/trip_detail/trip_detail_page.dart';
import 'package:beninconnect/features/voyages/presentation/pages/trip_publish/trip_publish_page.dart';
import 'package:beninconnect/features/voyages/presentation/pages/voyage_review/voyage_review_page.dart';
import 'package:beninconnect/features/voyages/presentation/pages/voyages/voyages_page.dart';
import 'package:beninconnect/features/voyages/presentation/pages/voyages_mine/voyages_mine_page.dart';
import 'package:beninconnect/features/jobs/presentation/pages/job_favorites/job_favorites_page.dart';
import 'package:beninconnect/features/jobs/presentation/pages/jobs/jobs_page.dart';
import 'package:beninconnect/features/media/presentation/pages/photo_viewer/logic/photo_viewer_args.dart';
import 'package:beninconnect/features/media/presentation/pages/photo_viewer/photo_viewer_page.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/conversation_page.dart';
import 'package:beninconnect/features/messages/presentation/pages/messages/messages_page.dart';
import 'package:beninconnect/features/messages/presentation/pages/new_conversation/new_conversation_page.dart';
import 'package:beninconnect/features/messages/presentation/pages/post_send/post_send_page.dart';
import 'package:beninconnect/features/notifications/presentation/pages/notifications/notifications_page.dart';
import 'package:beninconnect/features/onboarding/presentation/pages/onboarding/onboarding_page.dart';
import 'package:beninconnect/features/posts/presentation/pages/hashtag/hashtag_page.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_detail/post_detail_page.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/logic/post_editor_args.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/post_editor_page.dart';
import 'package:beninconnect/features/preferences/presentation/controllers/preferences_controller.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/profile_page.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile_edit/profile_edit_page.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile_qr/profile_qr_page.dart';
import 'package:beninconnect/features/settings/presentation/pages/settings/settings_page.dart';
import 'package:beninconnect/features/shell/presentation/pages/main_shell/main_shell_page.dart';
import 'package:beninconnect/features/splash/presentation/pages/splash/splash_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_state.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = RouterRefreshListenable();
  // Lien universel reçu avant la connexion (démarrage, session expirée).
  String? pendingLink;
  ref.listen(sessionControllerProvider, (_, _) => refresh.refresh());

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final session = ref.read(sessionControllerProvider);
      if (AppRedirect.shouldKeep(session, state.matchedLocation)) pendingLink = state.uri.toString();
      final target = AppRedirect.resolve(
        session: session,
        onboardingCompleted: ref.read(preferencesControllerProvider).onboardingCompleted,
        location: state.matchedLocation,
        pending: pendingLink,
      );
      if (session is SessionSignedIn) pendingLink = null;
      return target;
    },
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
      // /community/new avant /community/:id.
      GoRoute(path: AppRoutes.newCommunityPath, builder: (_, _) => const CommunityCreatePage()),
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
      // /post/new avant /post/:id.
      GoRoute(
        path: AppRoutes.newPostPath,
        builder: (_, state) => PostEditorPage(
          args: PostEditorArgs(communityId: state.uri.queryParameters['communityId']),
        ),
      ),
      GoRoute(
        path: AppRoutes.postPattern,
        builder: (_, state) => PostDetailPage(
          postId: _id(state),
          focusComments: state.uri.queryParameters['focus'] == 'comments',
        ),
        routes: [
          GoRoute(
            path: AppRoutes.editSegment,
            builder: (_, state) => PostEditorPage(args: PostEditorArgs(editPostId: _id(state))),
          ),
          GoRoute(path: AppRoutes.sendSegment, builder: (_, state) => PostSendPage(postId: _id(state))),
        ],
      ),
      GoRoute(
        path: AppRoutes.tagPattern,
        builder: (_, state) => HashtagPage(rawTag: state.pathParameters['tag'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.photos,
        builder: (_, state) => PhotoViewerPage(
          args: state.extra is PhotoViewerArgs ? state.extra! as PhotoViewerArgs : const PhotoViewerArgs(paths: []),
        ),
      ),
      GoRoute(path: AppRoutes.notifications, builder: (_, _) => const NotificationsPage()),
      GoRoute(path: AppRoutes.search, builder: (_, _) => const SearchPage()),
      GoRoute(path: AppRoutes.voyages, builder: (_, _) => const VoyagesPage()),
      GoRoute(
        path: AppRoutes.tripPublishPath,
        builder: (_, state) => TripPublishPage(tripId: state.uri.queryParameters['id']),
      ),
      GoRoute(
        path: AppRoutes.voyagesMinePath,
        builder: (_, state) => VoyagesMinePage(sent: state.uri.queryParameters['tab'] == 'sent'),
      ),
      GoRoute(path: AppRoutes.routeAlerts, builder: (_, _) => const RouteAlertsPage()),
      GoRoute(
        path: AppRoutes.tripBookPath,
        builder: (_, state) => TripBookPage(tripId: state.uri.queryParameters['tripId'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.deliverPath,
        builder: (_, state) => BookingDeliverPage(
          bookingId: state.uri.queryParameters['id'] ?? '',
          senderName: state.uri.queryParameters['name'],
        ),
      ),
      GoRoute(
        path: AppRoutes.voyageReviewPath,
        builder: (_, state) => VoyageReviewPage(
          bookingId: state.uri.queryParameters['id'] ?? '',
          name: state.uri.queryParameters['name'],
        ),
      ),
      GoRoute(path: AppRoutes.tripPattern, builder: (_, state) => TripDetailPage(tripId: _id(state))),
      GoRoute(path: AppRoutes.services, builder: (_, _) => const ServicesPage()),
      GoRoute(
        path: AppRoutes.serviceSearchPath,
        builder: (_, state) {
          final q = state.uri.queryParameters;
          return ServiceSearchPage(
            args: (categoryId: q['categoryId'], query: q['q'], city: q['city'], country: q['country']),
          );
        },
      ),
      GoRoute(path: AppRoutes.serviceFavorites, builder: (_, _) => const ServiceFavoritesPage()),
      GoRoute(
        path: AppRoutes.serviceRequestsPath,
        builder: (_, state) => ServiceRequestsPage(received: state.uri.queryParameters['role'] == 'provider'),
      ),
      GoRoute(
        path: AppRoutes.serviceQuotePath,
        builder: (_, state) {
          final q = state.uri.queryParameters;
          return ServiceQuotePage(
            args: (offeringId: q['offeringId'] ?? '', title: q['title'] ?? '', provider: q['provider'] ?? ''),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.serviceReviewPath,
        builder: (_, state) => ServiceReviewPage(
          requestId: state.uri.queryParameters['requestId'] ?? '',
          provider: state.uri.queryParameters['provider'],
        ),
      ),
      GoRoute(path: AppRoutes.providerSpace, builder: (_, _) => const ProviderSpacePage()),
      GoRoute(path: AppRoutes.providerProfile, builder: (_, _) => const ProviderProfilePage()),
      GoRoute(
        path: AppRoutes.offeringPath,
        builder: (_, state) => OfferingFormPage(
          offeringId: state.uri.queryParameters['id'],
          first: state.uri.queryParameters['first'] == '1',
        ),
      ),
      GoRoute(path: AppRoutes.serviceProviderPattern, builder: (_, state) => ProviderDetailPage(providerId: _id(state))),
      GoRoute(path: AppRoutes.jobs, builder: (_, _) => const JobsPage()),
      // /jobs/favorites avant /jobs/:id.
      GoRoute(path: AppRoutes.jobFavorites, builder: (_, _) => const JobFavoritesPage()),
      GoRoute(path: AppRoutes.jobPattern, builder: (_, state) => JobDetailPage(jobId: _id(state))),
      GoRoute(path: AppRoutes.events, builder: (_, _) => const EventsPage()),
      // /events/new avant /events/:id.
      GoRoute(
        path: AppRoutes.newEventPath,
        builder: (_, state) => EventCreatePage(communityId: state.uri.queryParameters['communityId']),
      ),
      GoRoute(path: AppRoutes.eventPattern, builder: (_, state) => EventDetailPage(eventId: _id(state))),
      // /conversation/new avant /conversation/:id.
      GoRoute(path: AppRoutes.newConversation, builder: (_, _) => const NewConversationPage()),
      GoRoute(
        path: AppRoutes.conversationPattern,
        builder: (_, state) => ConversationPage(conversationId: _id(state)),
      ),
      GoRoute(
        path: AppRoutes.userPattern,
        builder: (_, state) => ProfilePage(userId: _id(state), showBack: true),
        routes: [
          GoRoute(path: AppRoutes.qrSegment, builder: (_, state) => ProfileQrPage(userId: _id(state))),
        ],
      ),
      // Avant l'onglet /profile.
      GoRoute(path: AppRoutes.profileEdit, builder: (_, _) => const ProfileEditPage()),
      GoRoute(path: AppRoutes.settings, builder: (_, _) => const SettingsPage()),
      GoRoute(path: AppRoutes.blockedUsers, builder: (_, _) => const BlockedUsersPage()),
      GoRoute(path: AppRoutes.deleteAccount, builder: (_, _) => const DeleteAccountPage()),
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
