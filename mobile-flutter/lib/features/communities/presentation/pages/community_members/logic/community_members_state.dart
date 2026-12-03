import 'package:beninconnect/core/utils/text_search.dart';
import 'package:beninconnect/features/communities/domain/entities/community_member.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/models/load_status.dart';

/// Membres d'une communauté et recherche.
class CommunityMembersState {
  const CommunityMembersState({
    this.status = LoadStatus.loading,
    this.communityName,
    this.members = const [],
    this.search = '',
    this.errorMessage,
  });

  final LoadStatus status;
  final String? communityName;
  final List<CommunityMember> members;
  final String search;
  final String? errorMessage;

  /// « Profession · Ville, Pays », ou le lieu seul.
  static String subtitleOf(User user) =>
      [user.profession, user.location].where((s) => s.isNotEmpty).join(' · ');

  List<CommunityMember> get visibleMembers => search.trim().isEmpty
      ? members
      : members
          .where((m) =>
              TextSearch.matches(m.user.displayName, search) ||
              TextSearch.matches(subtitleOf(m.user), search))
          .toList();

  CommunityMembersState copyWith({
    LoadStatus? status,
    String? communityName,
    List<CommunityMember>? members,
    String? search,
    String? errorMessage,
  }) {
    return CommunityMembersState(
      status: status ?? this.status,
      communityName: communityName ?? this.communityName,
      members: members ?? this.members,
      search: search ?? this.search,
      errorMessage: errorMessage,
    );
  }
}
