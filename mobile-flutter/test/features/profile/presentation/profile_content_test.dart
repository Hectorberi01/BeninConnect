import 'package:beninconnect/features/communities/domain/entities/community_visibility.dart';
import 'package:beninconnect/features/posts/domain/entities/post_visibility.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/logic/profile_content.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../communities/community_fixture.dart';
import '../../posts/post_fixture.dart';

void main() {
  final posts = [
    postFixture(id: 'p1', likedBy: const ['a', 'b']),
    postFixture(id: 'p2', visibility: PostVisibility.communityMembers, likedBy: const ['c']),
    postFixture(id: 'p3', visibility: PostVisibility.onlyMe),
  ];
  final communities = [
    communityFixture(id: 'c1'),
    communityFixture(id: 'c2', visibility: CommunityVisibility.private),
  ];

  test('un visiteur ne voit que le public', () {
    final content = ProfileContent.of(posts, communities, isMe: false);
    expect(content.posts.map((p) => p.id), ['p1']);
    expect(content.communities.map((c) => c.id), ['c1']);
    expect(content.likeCount, 2);
  });

  test('le membre voit tout son profil', () {
    final content = ProfileContent.of(posts, communities, isMe: true);
    expect(content.posts, hasLength(3));
    expect(content.communities, hasLength(2));
    expect(content.likeCount, 3);
  });

  test('la vue Fil se limite aux plus récentes', () {
    final many = [for (var i = 0; i < 15; i++) postFixture(id: 'p$i')];
    expect(ProfileContent.of(many, const [], isMe: true).recentPosts, hasLength(ProfileContent.recentCount));
  });
}
