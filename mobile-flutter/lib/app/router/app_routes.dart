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

  static String community(String id) => '/community/$id';
  static String communityMembers(String id) => '/community/$id/$communityMembersSegment';

  /// Écrans accessibles sans session.
  static const public = {onboarding, login, register, verifyEmail, forgotPassword};

  static String loginFor(String email) => _withEmail(login, email);
  static String verifyEmailFor(String email) => _withEmail(verifyEmail, email);
  static String forgotPasswordFor(String email) => _withEmail(forgotPassword, email);

  static String _withEmail(String path, String email) => email.trim().isEmpty
      ? path
      : Uri(path: path, queryParameters: {'email': email.trim()}).toString();
}
