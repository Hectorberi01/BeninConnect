import 'dart:async';

import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Changement d'une publication, diffusé à tous les écrans qui l'affichent.
sealed class PostEvent {
  const PostEvent();
}

class PostChanged extends PostEvent {
  const PostChanged(this.post);
  final Post post;
}

/// Nouvelle publication : ajoutée en tête des listes concernées.
class PostCreated extends PostEvent {
  const PostCreated(this.post);
  final Post post;
}

class PostRemoved extends PostEvent {
  const PostRemoved(this.postId);
  final String postId;
}

/// Membre bloqué : ses publications disparaissent.
class AuthorHidden extends PostEvent {
  const AuthorHidden(this.userId);
  final String userId;
}

class PostEventBus {
  final _controller = StreamController<PostEvent>.broadcast();

  Stream<PostEvent> get stream => _controller.stream;

  void emit(PostEvent event) => _controller.add(event);

  void dispose() => _controller.close();
}

final postEventBusProvider = Provider<PostEventBus>((ref) {
  final bus = PostEventBus();
  ref.onDispose(bus.dispose);
  return bus;
});
