import 'package:beninconnect/core/config/app_config.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';

/// Texte partagé hors de l'application : extrait et lien public.
abstract final class PostShareMessage {
  static const _excerptLength = 200;

  static String build(Post post, String authorName) {
    final content = post.content.length > _excerptLength
        ? '${post.content.substring(0, _excerptLength).trimRight()}…'
        : post.content;
    return '$authorName sur BéninConnect :\n\n« $content »\n\n${AppConfig.siteUrl}/post/${post.id}';
  }
}
