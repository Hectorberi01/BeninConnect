import 'dart:async';

/// Signale un 401 reçu avec un jeton : la session doit être fermée.
class SessionExpiredEvents {
  final _controller = StreamController<void>.broadcast();

  Stream<void> get stream => _controller.stream;

  void notify() => _controller.add(null);

  void dispose() => _controller.close();
}
