import 'package:beninconnect/features/users/domain/entities/user.dart';

/// Profil envoyé à l'API. Image null : inchangée ; chaîne vide : retirée.
class ProfileUpdate {
  const ProfileUpdate({
    required this.firstName,
    required this.lastName,
    required this.profession,
    required this.country,
    required this.city,
    required this.bio,
    required this.interests,
    this.avatarImage,
    this.coverImage,
  });

  /// Profil actuel, images inchangées.
  factory ProfileUpdate.of(User user) => ProfileUpdate(
        firstName: user.firstName,
        lastName: user.lastName,
        profession: user.profession,
        country: user.country,
        city: user.city,
        bio: user.bio,
        interests: user.interests,
      );

  final String firstName;
  final String lastName;
  final String profession;
  final String country;
  final String city;
  final String bio;
  final List<String> interests;
  final String? avatarImage;
  final String? coverImage;

  ProfileUpdate withImages({String? avatarImage, String? coverImage}) => ProfileUpdate(
        firstName: firstName,
        lastName: lastName,
        profession: profession,
        country: country,
        city: city,
        bio: bio,
        interests: interests,
        avatarImage: avatarImage ?? this.avatarImage,
        coverImage: coverImage ?? this.coverImage,
      );
}
