import 'dart:convert';

import 'package:beninconnect/features/messages/data/datasources/realtime/hub_frame.dart';
import 'package:beninconnect/features/messages/data/datasources/realtime/reconnect_policy.dart';
import 'package:beninconnect/features/messages/data/datasources/realtime/signalr_protocol.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const rs = SignalRProtocol.separator;

  test('poignée de main et ping terminés par le séparateur', () {
    expect(SignalRProtocol.handshake(), endsWith(rs));
    expect(jsonDecode(SignalRProtocol.handshake().replaceAll(rs, '')), {'protocol': 'json', 'version': 1});
    expect(SignalRProtocol.ping(), '{"type":6}$rs');
  });

  test('appel sans réponse attendue', () {
    final frame = jsonDecode(SignalRProtocol.invocation('Typing', ['c1']).replaceAll(rs, ''));
    expect(frame, {'type': 1, 'target': 'Typing', 'arguments': ['c1']});
  });

  test('plusieurs trames dans un même message', () {
    final frames = SignalRProtocol.parse('{}$rs{"type":1,"target":"typing","arguments":["c1","u2"]}$rs{"type":6}$rs');
    expect(frames, hasLength(3));
    expect(frames[0], isA<HandshakeFrame>().having((f) => f.error, 'error', isNull));
    expect(frames[1], isA<InvocationFrame>().having((f) => f.target, 'target', 'typing'));
    expect(frames[2], isA<PingFrame>());
  });

  test('refus de poignée de main et fermeture', () {
    expect(SignalRProtocol.parse('{"error":"refus"}$rs').single, isA<HandshakeFrame>().having((f) => f.error, 'error', 'refus'));
    expect(
      SignalRProtocol.parse('{"type":7,"allowReconnect":true}$rs').single,
      isA<CloseFrame>().having((f) => f.allowReconnect, 'allowReconnect', isTrue),
    );
  });

  test('délais de reconnexion, puis 30 s', () {
    expect(ReconnectPolicy.delayFor(0), Duration.zero);
    expect(ReconnectPolicy.delayFor(2), const Duration(seconds: 5));
    expect(ReconnectPolicy.delayFor(12), const Duration(seconds: 30));
  });
}
