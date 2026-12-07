/// Délais entre deux tentatives de connexion (puis 30 s en boucle).
abstract final class ReconnectPolicy {
  static const delays = [
    Duration.zero,
    Duration(seconds: 2),
    Duration(seconds: 5),
    Duration(seconds: 10),
    Duration(seconds: 30),
  ];

  static Duration delayFor(int attempt) => delays[attempt.clamp(0, delays.length - 1)];
}
