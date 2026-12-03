/// Membre de BéninConnect.
class User {
  const User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.profession,
    required this.country,
    required this.city,
    required this.originCity,
    required this.bio,
    required this.interests,
    required this.avatarColor,
    required this.avatarImage,
    required this.coverImage,
    required this.joinedAt,
    required this.isEmailVerified,
    required this.isOfficial,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String profession;
  final String country;
  final String city;
  final String originCity;
  final String bio;
  final List<String> interests;

  /// Couleur « #RRGGBB » de l'avatar sans photo.
  final String avatarColor;
  final String? avatarImage;
  final String? coverImage;
  final DateTime joinedAt;
  final bool isEmailVerified;

  /// Compte officiel : badge vérifié.
  final bool isOfficial;

  String get displayName => '$firstName $lastName'.trim();

  String get initials {
    final first = firstName.isEmpty ? '' : firstName[0];
    final last = lastName.isEmpty ? '' : lastName[0];
    return '$first$last'.toUpperCase();
  }

  /// « Lyon, France ».
  String get location => [city, country].where((s) => s.isNotEmpty).join(', ');
}
