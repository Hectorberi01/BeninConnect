import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/network/auth_token_holder.dart';
import 'package:beninconnect/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:beninconnect/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:beninconnect/features/auth/domain/entities/auth_session.dart';
import 'package:beninconnect/features/auth/domain/entities/registration.dart';
import 'package:beninconnect/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._local, this._tokenHolder);

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;
  final AuthTokenHolder _tokenHolder;

  @override
  Future<AuthSession> login({required String email, required String password}) =>
      _remote.login(email, password);

  @override
  Future<void> register(Registration registration) => _remote.register(registration);

  @override
  Future<AuthSession> verifyEmail({required String email, required String code}) =>
      _remote.verifyEmail(email, code);

  @override
  Future<void> resendVerificationCode(String email) => _remote.resendCode(email);

  @override
  Future<void> requestPasswordReset(String email) => _remote.forgotPassword(email);

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) =>
      _remote.resetPassword(email, code, newPassword);

  @override
  Future<AuthSession?> restoreSession() async {
    final token = await _local.readToken();
    if (token == null) return null;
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
  Future<void> saveSession(AuthSession session, {required bool remember}) async {
    _tokenHolder.token = session.token;
    if (remember) {
      await _local.saveToken(session.token);
      await _local.cacheUser(session.user);
    } else {
      await _local.deleteToken();
      await _local.deleteCachedUser();
    }
  }

  @override
  Future<void> clearSession() async {
    _tokenHolder.token = null;
    await _local.deleteToken();
    await _local.deleteCachedUser();
  }
}
