import 'package:beninconnect/features/users/domain/entities/user.dart';

/// Session ouverte : jeton JWT et membre connecté.
class AuthSession {
  const AuthSession({required this.token, required this.user});

  final String token;
  final User user;
}
