import 'package:beninconnect/features/auth/domain/entities/auth_session.dart';
import 'package:beninconnect/features/auth/domain/entities/registration.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';

abstract interface class AuthRepository {
  Future<AuthSession> login({required String email, required String password});

  Future<void> register(Registration registration);

  Future<AuthSession> verifyEmail({required String email, required String code});

  Future<void> resendVerificationCode(String email);

  Future<void> requestPasswordReset(String email);

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });

  /// Session mémorisée ; null si aucune ou jeton refusé. Hors ligne : dernier profil connu.
  Future<AuthSession?> restoreSession();

  /// Active le jeton ; le mémorise si remember est vrai.
  Future<void> saveSession(AuthSession session, {required bool remember});

  Future<void> clearSession();

  /// Profil modifié : remplace le profil mémorisé (si la session l'est).
  Future<void> updateCachedUser(User user);
}
