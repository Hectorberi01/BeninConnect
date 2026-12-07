/// Chemins des écrans.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const verifyEmail = '/verify-email';
  static const forgotPassword = '/forgot-password';

  static const home = '/home';
  static const communities = '/communities';
  static const messages = '/messages';
  static const profile = '/profile';

  static const communityPattern = '/community/:id';
  static const communityMembersSegment = 'members';

  static const newPostPath = '/post/new';
  static const postPattern = '/post/:id';
  static const editSegment = 'edit';
  static const newCommunityPath = '/community/new';
  static const tagPattern = '/tag/:tag';
  static const photos = '/photos';

  static const notifications = '/notifications';
  static const search = '/search';
  static const jobs = '/jobs';
  static const jobFavorites = '/jobs/favorites';
  static const jobPattern = '/jobs/:id';
  static const voyages = '/voyages';
  static const tripPublishPath = '/voyages/publish';
  static const voyagesMinePath = '/voyages/mine';
  static const routeAlerts = '/voyages/alerts';
  static const tripBookPath = '/voyages/book';
  static const deliverPath = '/voyages/deliver';
  static const voyageReviewPath = '/voyages/review';
  static const tripPattern = '/voyages/trip/:id';
  static const services = '/services';
  static const serviceSearchPath = '/services/search';
  static const serviceFavorites = '/services/favorites';
  static const serviceRequestsPath = '/services/requests';
  static const serviceQuotePath = '/services/request';
  static const serviceReviewPath = '/services/review';
  static const providerSpace = '/services/me';
  static const providerProfile = '/services/profile';
  static const offeringPath = '/services/offering';
  static const serviceProviderPattern = '/services/provider/:id';
  static const events = '/events';
  static const newEventPath = '/events/new';
  static const eventPattern = '/events/:id';
  static const newConversation = '/conversation/new';
  static const conversationPattern = '/conversation/:id';
  static const sendSegment = 'send';

  static const userPattern = '/user/:id';
  static const qrSegment = 'qr';
  static const profileEdit = '/profile/edit';
  static const settings = '/settings';
  static const blockedUsers = '/account/blocked';
  static const deleteAccount = '/account/delete';

  /// focusComments : la page s'ouvre sur les commentaires.
  static String post(String id, {bool focusComments = false}) =>
      focusComments ? '/post/$id?focus=comments' : '/post/$id';
  static String newPost({String? communityId}) => communityId == null
      ? newPostPath
      : Uri(path: newPostPath, queryParameters: {'communityId': communityId}).toString();
  static String editPost(String id) => '/post/$id/$editSegment';
  static String tag(String tag) => '/tag/${Uri.encodeComponent(tag)}';

  static String job(String id) => '/jobs/$id';
  static String trip(String id) => '/voyages/trip/$id';

  /// id : trajet à modifier.
  static String tripPublish({String? id}) => _query(tripPublishPath, {'id': ?id});

  /// sent : onglet « Mes envois ».
  static String voyagesMine({bool sent = false}) => sent ? _query(voyagesMinePath, {'tab': 'sent'}) : voyagesMinePath;
  static String tripBook(String tripId) => _query(tripBookPath, {'tripId': tripId});
  static String deliver({required String bookingId, required String name}) =>
      _query(deliverPath, {'id': bookingId, 'name': name});
  static String voyageReview({required String bookingId, required String name}) =>
      _query(voyageReviewPath, {'id': bookingId, 'name': name});

  static String serviceProvider(String id) => '/services/provider/$id';
  static String serviceSearch({String? categoryId, String? query, String? city, String? country}) => _query(
        serviceSearchPath,
        {'categoryId': ?categoryId, 'q': ?query, 'city': ?city, 'country': ?country},
      );
  static String serviceRequests({bool received = false}) =>
      received ? _query(serviceRequestsPath, {'role': 'provider'}) : serviceRequestsPath;
  static String serviceQuote({required String offeringId, required String title, required String provider}) =>
      _query(serviceQuotePath, {'offeringId': offeringId, 'title': title, 'provider': provider});
  static String serviceReview({required String requestId, required String provider}) =>
      _query(serviceReviewPath, {'requestId': requestId, 'provider': provider});

  /// first : première offre après la création du profil.
  static String offering({String? id, bool first = false}) =>
      _query(offeringPath, {'id': ?id, 'first': ?(first ? '1' : null)});

  static String event(String id) => '/events/$id';
  static String newEvent({String? communityId}) => communityId == null
      ? newEventPath
      : Uri(path: newEventPath, queryParameters: {'communityId': communityId}).toString();

  static String conversation(String id) => '/conversation/$id';
  static String postSend(String postId) => '/post/$postId/$sendSegment';

  static String user(String id) => '/user/$id';
  static String userQr(String id) => '/user/$id/$qrSegment';

  static String community(String id) => '/community/$id';
  static String communityMembers(String id) => '/community/$id/$communityMembersSegment';

  /// Liens universels (https://monbenin.com/…) : ouverts dans l'app, gardés le temps de la connexion.
  static const deepLinkPrefixes = ['/post/', '/user/', '/events/', '/community/'];

  static bool isDeepLink(String location) => deepLinkPrefixes.any(location.startsWith);

  /// Écrans accessibles sans session.
  static const public = {onboarding, login, register, verifyEmail, forgotPassword};

  static String loginFor(String email) => _withEmail(login, email);
  static String verifyEmailFor(String email) => _withEmail(verifyEmail, email);
  static String forgotPasswordFor(String email) => _withEmail(forgotPassword, email);

  static String _query(String path, Map<String, String> params) =>
      params.isEmpty ? path : Uri(path: path, queryParameters: params).toString();

  static String _withEmail(String path, String email) => email.trim().isEmpty
      ? path
      : Uri(path: path, queryParameters: {'email': email.trim()}).toString();
}
