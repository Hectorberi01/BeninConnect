import 'package:beninconnect/core/network/api_client.dart';
import 'package:beninconnect/features/auth/data/models/auth_session_model.dart';
import 'package:beninconnect/features/auth/data/models/registration_model.dart';
import 'package:beninconnect/features/auth/domain/entities/auth_session.dart';
import 'package:beninconnect/features/auth/domain/entities/registration.dart';
import 'package:beninconnect/features/users/data/models/user_model.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';

/// Appels HTTP de api/auth.
class AuthRemoteDataSource {
  AuthRemoteDataSource(this._api);

  final ApiClient _api;

  Future<AuthSession> login(String email, String password) async =>
      AuthSessionModel.fromJson(await _postJson('api/auth/login', {'email': email, 'password': password}));

  Future<void> register(Registration registration) =>
      _api.post('api/auth/register', body: RegistrationModel.toJson(registration));

  Future<AuthSession> verifyEmail(String email, String code) async =>
      AuthSessionModel.fromJson(await _postJson('api/auth/verify-email', {'email': email, 'code': code}));

  Future<void> resendCode(String email) =>
      _api.post('api/auth/resend-code', body: {'email': email});

  Future<void> forgotPassword(String email) =>
      _api.post('api/auth/forgot-password', body: {'email': email});

  Future<void> resetPassword(String email, String code, String newPassword) => _api.post(
        'api/auth/reset-password',
        body: {'email': email, 'code': code, 'newPassword': newPassword},
      );

  /// Membre du jeton courant.
  Future<User> me() async =>
      UserModel.fromJson(await _api.get('api/auth/me') as Map<String, Object?>);

  Future<Map<String, Object?>> _postJson(String path, Map<String, Object?> body) async =>
      await _api.post(path, body: body) as Map<String, Object?>;
}
