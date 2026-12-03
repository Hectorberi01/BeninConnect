import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/communities/domain/entities/community_member.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_detail/logic/community_tab.dart';
import 'package:beninconnect/features/feed/domain/entities/post.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/models/load_status.dart';

/// État de la page d'une communauté.
class CommunityDetailState {
  const CommunityDetailState({
    this.status = LoadStatus.loading,
    this.community,
    this.posts = const [],
    this.authors = const {},
    this.members = const [],
    this.tab = CommunityTab.posts,
    this.errorMessage,
  });

  final LoadStatus status;
  final Community? community;
  final List<Post> posts;
  final Map<String, User> authors;
  final List<CommunityMember> members;
  final CommunityTab tab;
  final String? errorMessage;

  CommunityDetailState copyWith({
    LoadStatus? status,
    Community? community,
    List<Post>? posts,
    Map<String, User>? authors,
    List<CommunityMember>? members,
    CommunityTab? tab,
    String? errorMessage,
  }) {
    return CommunityDetailState(
      status: status ?? this.status,
      community: community ?? this.community,
      posts: posts ?? this.posts,
      authors: authors ?? this.authors,
      members: members ?? this.members,
      tab: tab ?? this.tab,
      errorMessage: errorMessage,
    );
  }
}
