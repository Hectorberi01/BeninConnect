import 'package:beninconnect/features/profile/domain/entities/profile_update.dart';

abstract final class ProfileUpdateModel {
  static Map<String, Object?> toJson(ProfileUpdate u) => {
        'firstName': u.firstName.trim(),
        'lastName': u.lastName.trim(),
        'profession': u.profession.trim(),
        'country': u.country.trim(),
        'city': u.city.trim(),
        'bio': u.bio.trim(),
        'interests': u.interests,
        'avatarImage': u.avatarImage,
        'coverImage': u.coverImage,
      };
}
