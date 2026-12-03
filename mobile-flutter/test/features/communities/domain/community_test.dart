import 'package:beninconnect/features/communities/domain/entities/community_visibility.dart';
import 'package:beninconnect/features/communities/domain/entities/membership_status.dart';
import 'package:flutter_test/flutter_test.dart';

import '../community_fixture.dart';

void main() {
  group('statut du membre', () {
    final community = communityFixture(memberIds: ['owner', 'u1']);

    test('créateur', () => expect(community.membershipOf('owner', {}), MembershipStatus.owner));
    test('membre', () => expect(community.membershipOf('u1', {}), MembershipStatus.member));
    test('demande en attente', () => expect(community.membershipOf('u2', {'c1'}), MembershipStatus.pending));
    test('aucun lien', () => expect(community.membershipOf('u2', {}), MembershipStatus.none));
  });

  test('seuls membres et créateur ont accès au contenu', () {
    expect(MembershipStatus.member.hasAccess, isTrue);
    expect(MembershipStatus.owner.hasAccess, isTrue);
    expect(MembershipStatus.pending.hasAccess, isFalse);
  });

  group('contenu restreint', () {
    final private = communityFixture(visibility: CommunityVisibility.private, memberIds: ['owner', 'u1']);

    test('masqué aux non-membres d\'une communauté privée', () {
      expect(private.isRestrictedFor('u2'), isTrue);
    });
    test('visible des membres', () => expect(private.isRestrictedFor('u1'), isFalse));
    test('toujours visible dans une communauté publique', () {
      expect(communityFixture().isRestrictedFor('u2'), isFalse);
    });
  });

  test('lieu : « International » sans ville ni pays', () {
    expect(communityFixture(city: '', country: '').location, 'International');
    expect(communityFixture().location, 'Lyon, France');
  });
}
