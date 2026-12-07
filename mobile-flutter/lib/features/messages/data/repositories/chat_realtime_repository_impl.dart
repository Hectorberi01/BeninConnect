import 'dart:async';

import 'package:beninconnect/features/messages/data/datasources/realtime/chat_hub_socket.dart';
import 'package:beninconnect/features/messages/data/datasources/realtime/hub_frame.dart';
import 'package:beninconnect/features/messages/data/models/message_model.dart';
import 'package:beninconnect/features/messages/domain/entities/chat_event.dart';
import 'package:beninconnect/features/messages/domain/repositories/chat_realtime_repository.dart';

class ChatRealtimeRepositoryImpl implements ChatRealtimeRepository {
  ChatRealtimeRepositoryImpl(this._socket) {
    _socket.invocations.listen((frame) {
      if (toEvent(frame) case final event?) _events.add(event);
    });
    _socket.reconnections.listen((_) => _events.add(const RealtimeReconnected()));
  }

  final ChatHubSocket _socket;
  final _events = StreamController<ChatEvent>.broadcast();

  @override
  Stream<ChatEvent> get events => _events.stream;

  @override
  void start() => _socket.start();

  @override
  void stop() => _socket.stop();

  @override
  void resume() => _socket.resume();

  @override
  void sendTyping(String conversationId) => _socket.invoke('Typing', [conversationId]);

  /// Méthodes appelées par le serveur (voir ChatHub.cs).
  static ChatEvent? toEvent(InvocationFrame frame) {
    final args = frame.arguments;
    try {
      return switch (frame.target) {
        'messageCreated' => MessageCreated(MessageModel.fromJson(args[0]! as Map<String, Object?>)),
        'messageUpdated' => MessageUpdated(MessageModel.fromJson(args[0]! as Map<String, Object?>)),
        'conversationRead' => ConversationRead(args[0]! as String, args[1]! as String),
        'typing' => TypingStarted(args[0]! as String, args.length > 1 ? args[1] as String? ?? '' : ''),
        _ => null,
      };
    } catch (_) {
      return null;
    }
  }

  Future<void> dispose() async {
    await _socket.dispose();
    await _events.close();
  }
}
