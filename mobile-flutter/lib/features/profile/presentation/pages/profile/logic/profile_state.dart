import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/profile/presentation/controllers/profile_image_kind.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/logic/profile_posts_tab.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/models/load_status.dart';

/// État de la page profil.
class ProfileState {
  const ProfileState({
    this.status = LoadStatus.loading,
    this.user,
    this.posts = const [],
    this.communities = const [],
    this.tab = ProfilePostsTab.grid,
    this.savedPosts,
    this.isBlocked = false,
    this.changingImage,
    this.errorMessage,
  });

  final LoadStatus status;
  final User? user;
  final List<Post> posts;
  final List<Community> communities;
  final ProfilePostsTab tab;

  /// Chargées à la première ouverture de l'onglet « Enregistrés ».
  final List<Post>? savedPosts;
  final bool isBlocked;

  /// Photo en cours d'envoi.
  final ProfileImageKind? changingImage;
  final String? errorMessage;

  ProfileState copyWith({
    LoadStatus? status,
    User? user,
    List<Post>? posts,
    List<Community>? communities,
    ProfilePostsTab? tab,
    List<Post>? Function()? savedPosts,
    bool? isBlocked,
    ProfileImageKind? Function()? changingImage,
    String? errorMessage,
  }) {
    return ProfileState(
      status: status ?? this.status,
      user: user ?? this.user,
      posts: posts ?? this.posts,
      communities: communities ?? this.communities,
      tab: tab ?? this.tab,
      savedPosts: savedPosts == null ? this.savedPosts : savedPosts(),
      isBlocked: isBlocked ?? this.isBlocked,
      changingImage: changingImage == null ? this.changingImage : changingImage(),
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
