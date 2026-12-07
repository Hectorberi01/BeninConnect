import 'package:beninconnect/features/posts/di/posts_providers.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/users/di/users_providers.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Publication et son auteur, pour un aperçu (message partagé, envoi à un membre).
final postPreviewProvider = FutureProvider.autoDispose.family<({Post post, User? author}), String>((ref, postId) async {
  final post = await ref.watch(getPostProvider)(postId);
  final authors = await ref.watch(getUsersByIdsProvider)([post.authorId]);
  return (post: post, author: authors[post.authorId]);
});
