import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/communities/domain/entities/community_visibility.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/domain/entities/post_visibility.dart';

/// Ce que le profil montre : un visiteur ne voit que le public.
class ProfileContent {
  const ProfileContent._(this.posts, this.communities);

  factory ProfileContent.of(List<Post> posts, List<Community> communities, {required bool isMe}) =>
      ProfileContent._(
        [for (final p in posts) if (isMe || p.visibility == PostVisibility.public) p],
        [for (final c in communities) if (isMe || c.visibility == CommunityVisibility.public) c],
      );

  /// Publications affichées dans la vue « Fil ».
  static const recentCount = 10;

  final List<Post> posts;
  final List<Community> communities;

  List<Post> get recentPosts => posts.take(recentCount).toList();

  int get likeCount => posts.fold(0, (sum, p) => sum + p.likeCount);
}
