import 'dart:convert';

import 'package:beninconnect/features/messages/data/datasources/realtime/hub_frame.dart';

/// Protocole JSON de SignalR : trames JSON terminées par le séparateur 0x1E.
abstract final class SignalRProtocol {
  static const separator = '\u001e';

  static String handshake() => '{"protocol":"json","version":1}$separator';

  static String ping() => '{"type":6}$separator';

  /// Appel sans réponse attendue (pas d'invocationId).
  static String invocation(String target, List<Object?> arguments) =>
      '${jsonEncode({'type': 1, 'target': target, 'arguments': arguments})}$separator';

  /// Trames contenues dans un message WebSocket (une ou plusieurs).
  static List<HubFrame> parse(String data) => [
        for (final chunk in data.split(separator))
          if (chunk.trim().isNotEmpty) _frame(jsonDecode(chunk) as Map<String, Object?>),
      ];

  static HubFrame _frame(Map<String, Object?> json) => switch (json['type']) {
        null => HandshakeFrame(json['error'] as String?),
        1 => InvocationFrame(json['target'] as String? ?? '', json['arguments'] as List<Object?>? ?? const []),
        6 => const PingFrame(),
        7 => CloseFrame(error: json['error'] as String?, allowReconnect: json['allowReconnect'] == true),
        _ => const OtherFrame(),
      };
}
