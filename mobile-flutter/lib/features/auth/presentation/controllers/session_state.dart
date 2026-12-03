import 'package:beninconnect/features/users/domain/entities/user.dart';

/// État de la session, lu par le routeur pour les redirections.
sealed class SessionState {
  const SessionState();

  User? get user => null;
}

/// Démarrage : session pas encore vérifiée.
class SessionUnknown extends SessionState {
  const SessionUnknown();
}

class SessionSignedOut extends SessionState {
  const SessionSignedOut();
}

class SessionSignedIn extends SessionState {
  const SessionSignedIn(this.user);

  @override
  final User user;
}
