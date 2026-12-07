import 'package:beninconnect/features/communities/presentation/pages/communities/logic/communities_filter.dart';
import 'package:beninconnect/features/communities/presentation/pages/communities/logic/communities_sections_builder.dart';
import 'package:flutter_test/flutter_test.dart';

import '../community_fixture.dart';

void main() {
  final lyon = communityFixture(id: 'lyon', name: 'Diaspora Lyon', memberIds: ['owner', 'me']);
  final paris = communityFixture(id: 'paris', name: 'Diaspora Paris', city: 'Paris', category: 'Entrepreneuriat');
  final cotonou = communityFixture(id: 'cotonou', name: 'Tech Cotonou', city: 'Cotonou', country: 'Bénin');
  final all = [lyon, paris, cotonou];

  test('sépare mes communautés des recommandations', () {
    final sections = CommunitiesSectionsBuilder.build(
      communities: all,
      filter: const CommunitiesFilter(),
      userId: 'me',
    );

    expect(sections.map((s) => s.title), ['Mes communautés', 'Communautés recommandées']);
    expect(sections.first.communities.single.id, 'lyon');
    expect(sections.last.communities.map((c) => c.id), ['paris', 'cotonou']);
  });

  test('recherche sans tenir compte des accents', () {
    final sections = CommunitiesSectionsBuilder.build(
      communities: all,
      filter: const CommunitiesFilter(search: 'benin'),
      userId: 'me',
    );

    expect(sections.single.title, 'Résultats');
    expect(sections.single.communities.single.id, 'cotonou');
  });

  test('filtre par catégorie', () {
    final sections = CommunitiesSectionsBuilder.build(
      communities: all,
      filter: const CommunitiesFilter(category: 'Entrepreneuriat'),
      userId: 'me',
    );

    expect(sections.single.communities.single.id, 'paris');
  });

  test('aucun résultat : aucune section', () {
    final sections = CommunitiesSectionsBuilder.build(
      communities: all,
      filter: const CommunitiesFilter(search: 'Montréal'),
      userId: 'me',
    );

    expect(sections, isEmpty);
  });
}
