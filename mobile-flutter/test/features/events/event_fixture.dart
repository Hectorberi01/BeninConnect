import 'package:beninconnect/features/events/domain/entities/community_event.dart';

CommunityEvent eventFixture({
  String id = 'e1',
  String title = 'Afterwork de la diaspora',
  DateTime? startsAt,
  DateTime? endsAt,
  int? capacity,
  List<String> participantIds = const [],
}) =>
    CommunityEvent(
      id: id,
      title: title,
      description: 'Rencontre conviviale entre membres.',
      category: 'Networking',
      city: 'Lyon',
      country: 'France',
      address: '12 rue de la République',
      startsAt: startsAt ?? DateTime(2026, 12, 1, 18),
      endsAt: endsAt ?? DateTime(2026, 12, 1, 20),
      organizerId: 'u1',
      participantIds: participantIds,
      capacity: capacity,
    );
