import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/errors/review_redirect_exception.dart';
import 'package:beninconnect/core/network/api_endpoint.dart';
import 'package:beninconnect/core/network/auth_token_holder.dart';
import 'package:beninconnect/core/network/review_api.dart';
import 'package:beninconnect/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:beninconnect/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:beninconnect/features/auth/domain/entities/auth_session.dart';
import 'package:beninconnect/features/auth/domain/entities/registration.dart';
import 'package:beninconnect/features/auth/domain/repositories/auth_repository.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._local, this._tokenHolder, this._endpoint);

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;
  final AuthTokenHolder _tokenHolder;
  final ApiEndpoint _endpoint;

  @override
  Future<AuthSession> login({required String email, required String password}) =>
      _followReview(email, () => _remote.login(email, password));

  @override
  Future<void> register(Registration registration) =>
      _followReview(registration.email, () => _remote.register(registration));

  @override
  Future<AuthSession> verifyEmail({required String email, required String code}) =>
      _followReview(email, () => _remote.verifyEmail(email, code));

  @override
  Future<void> resendVerificationCode(String email) => _followReview(email, () => _remote.resendCode(email));

  @override
  Future<void> requestPasswordReset(String email) => _followReview(email, () => _remote.forgotPassword(email));

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) =>
      _followReview(email, () => _remote.resetPassword(email, code, newPassword));

  /// Compte de revue : la réponse 421 donne l'API de revue, l'appel y est refait.
  /// Un autre email revient à l'API normale.
  Future<T> _followReview<T>(String email, Future<T> Function() call) async {
    final normalized = email.trim().toLowerCase();
    if (_endpoint.review case final review? when review.email != normalized) _endpoint.useReview(null);
    try {
      return await call();
    } on ReviewRedirectException catch (redirect) {
      if (_endpoint.isReview) rethrow;
      _endpoint.useReview(ReviewApi(url: redirect.url, email: normalized));
      return call();
    }
  }

  @override
  Future<AuthSession?> restoreSession() async {
    final token = await _local.readToken();
    if (token == null) return null;
    _endpoint.useReview(await _local.readReviewApi());
    _tokenHolder.token = token;
    try {
      final user = await _remote.me();
      await _local.cacheUser(user);
      return AuthSession(token: token, user: user);
    } on AppException catch (error) {
      // Jeton refusé : seule raison d'effacer la session.
      if (error.isUnauthorized) {
        await clearSession();
        return null;
      }
      // Hors ligne ou serveur indisponible : dernier profil connu.
      final cached = _local.readCachedUser();
      if (cached == null) _tokenHolder.token = null;
      return cached == null ? null : AuthSession(token: token, user: cached);
    }
  }

  @override
  Future<void> updateCachedUser(User user) async {
    if (await _local.readToken() != null) await _local.cacheUser(user);
  }

  @override
  Future<void> saveSession(AuthSession session, {required bool remember}) async {
    _tokenHolder.token = session.token;
    if (remember) {
      await _local.saveToken(session.token);
      await _local.cacheUser(session.user);
      await _local.saveReviewApi(_endpoint.review);
    } else {
      await _local.deleteToken();
      await _local.deleteCachedUser();
      await _local.saveReviewApi(null);
    }
  }

  @override
  Future<void> clearSession() async {
    _tokenHolder.token = null;
    _endpoint.useReview(null);
    await _local.deleteToken();
    await _local.deleteCachedUser();
    await _local.saveReviewApi(null);
  }
}
