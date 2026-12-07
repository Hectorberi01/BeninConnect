import 'dart:async';
import 'dart:io';

import 'package:beninconnect/features/messages/data/datasources/realtime/hub_frame.dart';
import 'package:beninconnect/features/messages/data/datasources/realtime/reconnect_policy.dart';
import 'package:beninconnect/features/messages/data/datasources/realtime/signalr_protocol.dart';
import 'package:flutter/foundation.dart';

/// Connexion WebSocket au hub SignalR /hubs/chat, avec reconnexion automatique.
class ChatHubSocket {
  ChatHubSocket({required this.baseUrl, required this.token});

  /// Adresse de l'API en cours (http ou https), relue à chaque connexion.
  final String Function() baseUrl;

  /// Jeton de la session ; null : pas de connexion.
  final String? Function() token;

  /// Le serveur envoie un ping toutes les 15 s ; le client fait de même.
  static const _pingInterval = Duration(seconds: 15);

  final _invocations = StreamController<InvocationFrame>.broadcast();
  final _reconnections = StreamController<void>.broadcast();

  WebSocket? _socket;
  Timer? _pingTimer;
  Timer? _retryTimer;
  var _attempt = 0;
  var _active = false;
  var _connected = false;
  var _connectedOnce = false;
  var _connecting = false;

  Stream<InvocationFrame> get invocations => _invocations.stream;

  /// Connexion rétablie après une coupure.
  Stream<void> get reconnections => _reconnections.stream;

  bool get isConnected => _connected;

  void start() {
    if (_active) return;
    _active = true;
    _connectedOnce = false;
    _attempt = 0;
    _connect();
  }

  void stop() {
    _active = false;
    _retryTimer?.cancel();
    _retryTimer = null;
    _closeSocket();
  }

  /// Retour au premier plan.
  void resume() {
    if (!_active || _connected || _connecting) return;
    _retryTimer?.cancel();
    _retryTimer = null;
    _attempt = 0;
    _connect();
  }

  void invoke(String target, List<Object?> arguments) {
    if (_connected) _socket?.add(SignalRProtocol.invocation(target, arguments));
  }

  Uri get _uri {
    final api = Uri.parse(baseUrl());
    return api.replace(
      scheme: api.scheme == 'https' ? 'wss' : 'ws',
      path: '${api.path.endsWith('/') ? api.path : '${api.path}/'}hubs/chat',
      queryParameters: {'access_token': token()},
    );
  }

  Future<void> _connect() async {
    if (!_active || _connecting || token() == null) return;
    _connecting = true;
    try {
      final socket = await WebSocket.connect(_uri.toString());
      if (!_active) {
        await socket.close();
        return;
      }
      _socket = socket;
      socket.listen(_onData, onDone: _onClosed, onError: (Object _) => _onClosed(), cancelOnError: true);
      socket.add(SignalRProtocol.handshake());
    } catch (error) {
      if (kDebugMode) debugPrint('[temps réel] connexion impossible : $error');
      _scheduleRetry();
    } finally {
      _connecting = false;
    }
  }

  void _onData(Object? data) {
    if (data is! String) return;
    final List<HubFrame> frames;
    try {
      frames = SignalRProtocol.parse(data);
    } catch (_) {
      return;
    }
    for (final frame in frames) {
      switch (frame) {
        case HandshakeFrame(:final error):
          if (error != null) {
            _closeSocket();
            _scheduleRetry();
            return;
          }
          _onHandshake();
        case InvocationFrame():
          _invocations.add(frame);
        case CloseFrame(:final allowReconnect):
          _closeSocket();
          if (allowReconnect) _scheduleRetry();
        case PingFrame() || OtherFrame():
          break;
      }
    }
  }

  void _onHandshake() {
    _connected = true;
    _attempt = 0;
    if (_connectedOnce) _reconnections.add(null);
    _connectedOnce = true;
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(_pingInterval, (_) => _socket?.add(SignalRProtocol.ping()));
  }

  void _onClosed() {
    final wasActive = _socket != null;
    _closeSocket();
    if (wasActive) _scheduleRetry();
  }

  void _closeSocket() {
    _connected = false;
    _pingTimer?.cancel();
    _pingTimer = null;
    final socket = _socket;
    _socket = null;
    socket?.close().ignore();
  }

  void _scheduleRetry() {
    if (!_active || _retryTimer != null) return;
    final delay = ReconnectPolicy.delayFor(_attempt++);
    _retryTimer = Timer(delay, () {
      _retryTimer = null;
      _connect();
    });
  }

  Future<void> dispose() async {
    stop();
    await _invocations.close();
    await _reconnections.close();
  }
}
