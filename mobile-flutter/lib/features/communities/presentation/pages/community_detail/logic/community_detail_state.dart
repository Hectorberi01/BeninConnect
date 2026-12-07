import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/communities/domain/entities/community_member.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_detail/logic/community_tab.dart';
import 'package:beninconnect/features/events/domain/entities/community_event.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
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
    this.events = const [],
    this.tab = CommunityTab.posts,
    this.isUploadingCover = false,
    this.errorMessage,
  });

  final LoadStatus status;
  final Community? community;
  final List<Post> posts;
  final Map<String, User> authors;
  final List<CommunityMember> members;
  final List<CommunityEvent> events;
  final CommunityTab tab;
  final bool isUploadingCover;
  final String? errorMessage;

  CommunityDetailState copyWith({
    LoadStatus? status,
    Community? community,
    List<Post>? posts,
    Map<String, User>? authors,
    List<CommunityMember>? members,
    List<CommunityEvent>? events,
    CommunityTab? tab,
    bool? isUploadingCover,
    String? errorMessage,
  }) {
    return CommunityDetailState(
      status: status ?? this.status,
      community: community ?? this.community,
      posts: posts ?? this.posts,
      authors: authors ?? this.authors,
      members: members ?? this.members,
      events: events ?? this.events,
      tab: tab ?? this.tab,
      isUploadingCover: isUploadingCover ?? this.isUploadingCover,
      errorMessage: errorMessage,
    );
  }
}
