import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/communities/domain/entities/community_visibility.dart';

Community communityFixture({
  String id = 'c1',
  String name = 'Béninois de Lyon',
  String description = 'Entraide et sorties',
  String category = 'Vie associative',
  String city = 'Lyon',
  String country = 'France',
  CommunityVisibility visibility = CommunityVisibility.public,
  String ownerId = 'owner',
  List<String> memberIds = const ['owner'],
}) =>
    Community(
      id: id,
      name: name,
      description: description,
      category: category,
      country: country,
      city: city,
      visibility: visibility,
      coverImage: null,
      ownerId: ownerId,
      moderatorIds: const [],
      createdAt: DateTime(2026),
      memberIds: memberIds,
    );
