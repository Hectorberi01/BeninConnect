import 'package:beninconnect/features/posts/domain/entities/post_visibility.dart';

/// Règles d'une publication (mêmes que le serveur).
abstract final class PostRules {
  static const maxLength = 2000;
  static const minLength = 3;
  static const maxPhotos = 10;

  /// Message d'erreur, ou null si la publication est valide.
  static String? validate(String content, PostVisibility visibility, String? communityId) {
    final n = content.trim().length;
    if (n == 0) return 'Écrivez quelque chose avant de publier.';
    if (n < minLength) return 'La publication doit contenir au moins $minLength caractères.';
    if (n > maxLength) return 'La publication ne doit pas dépasser $maxLength caractères.';
    if (visibility == PostVisibility.communityMembers && communityId == null) {
      return 'Choisissez une communauté pour une publication réservée aux membres.';
    }
    return null;
  }
}
