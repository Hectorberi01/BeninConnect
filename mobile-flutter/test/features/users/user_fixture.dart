import 'package:beninconnect/features/users/domain/entities/user.dart';

User userFixture({
  String id = 'u1',
  String firstName = 'Awa',
  String? avatarImage,
  String? coverImage,
  bool isOfficial = false,
}) =>
    User(
      id: id,
      firstName: firstName,
      lastName: 'Houngbo',
      email: 'awa@example.com',
      profession: 'Ingénieure',
      country: 'France',
      city: 'Lyon',
      originCity: 'Ouidah',
      bio: 'Bonjour',
      interests: const ['Musique'],
      avatarColor: '#087F5B',
      avatarImage: avatarImage,
      coverImage: coverImage,
      joinedAt: DateTime(2026, 3, 1),
      isEmailVerified: true,
      isOfficial: isOfficial,
    );
