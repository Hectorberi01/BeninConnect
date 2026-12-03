import 'package:beninconnect/core/utils/text_search.dart';
import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/communities/presentation/pages/communities/logic/communities_filter.dart';
import 'package:beninconnect/features/communities/presentation/pages/communities/logic/community_section.dart';

/// Filtre la liste puis la sépare : mes communautés, puis les autres.
abstract final class CommunitiesSectionsBuilder {
  static List<CommunitySection> build({
    required List<Community> communities,
    required CommunitiesFilter filter,
    required String userId,
  }) {
    final query = filter.search.trim();
    final filtered = communities.where((c) {
      final inCategory = filter.category == null || c.category == filter.category;
      final inSearch = query.isEmpty ||
          TextSearch.matches(c.name, query) ||
          TextSearch.matches(c.description, query) ||
          TextSearch.matches(c.location, query);
      return inCategory && inSearch;
    });

    final mine = filtered.where((c) => c.memberIds.contains(userId)).toList();
    final others = filtered.where((c) => !c.memberIds.contains(userId)).toList();
    return [
      if (mine.isNotEmpty) CommunitySection(title: 'Mes communautés', communities: mine),
      if (others.isNotEmpty)
        CommunitySection(
          title: filter.isActive ? 'Résultats' : 'Communautés recommandées',
          communities: others,
        ),
    ];
  }
}
