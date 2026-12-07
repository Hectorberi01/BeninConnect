/// Trame du protocole JSON de SignalR.
sealed class HubFrame {
  const HubFrame();
}

/// Réponse à la poignée de main ; error non nul : refusée.
class HandshakeFrame extends HubFrame {
  const HandshakeFrame(this.error);
  final String? error;
}

/// Appel d'une méthode du client par le serveur.
class InvocationFrame extends HubFrame {
  const InvocationFrame(this.target, this.arguments);
  final String target;
  final List<Object?> arguments;
}

class PingFrame extends HubFrame {
  const PingFrame();
}

/// Fermeture demandée par le serveur.
class CloseFrame extends HubFrame {
  const CloseFrame({this.error, this.allowReconnect = false});
  final String? error;
  final bool allowReconnect;
}

/// Trame sans usage ici (résultat d'appel, flux…).
class OtherFrame extends HubFrame {
  const OtherFrame();
}
