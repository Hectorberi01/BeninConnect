import 'package:beninconnect/features/users/domain/entities/user.dart';

/// Conversion JSON ⇄ User (mêmes champs que le DTO de l'API).
abstract final class UserModel {
  static User fromJson(Map<String, Object?> json) => User(
        id: json['id'] as String,
        firstName: json['firstName'] as String? ?? '',
        lastName: json['lastName'] as String? ?? '',
        email: json['email'] as String? ?? '',
        profession: json['profession'] as String? ?? '',
        country: json['country'] as String? ?? '',
        city: json['city'] as String? ?? '',
        originCity: json['originCity'] as String? ?? '',
        bio: json['bio'] as String? ?? '',
        interests: (json['interests'] as List<Object?>? ?? const []).whereType<String>().toList(),
        avatarColor: json['avatarColor'] as String? ?? '#087F5B',
        avatarImage: json['avatarImage'] as String?,
        coverImage: json['coverImage'] as String?,
        joinedAt: DateTime.tryParse(json['joinedAt'] as String? ?? '') ?? DateTime.now(),
        isEmailVerified: json['isEmailVerified'] as bool? ?? false,
        isOfficial: json['isOfficial'] as bool? ?? false,
      );

  static Map<String, Object?> toJson(User user) => {
        'id': user.id,
        'firstName': user.firstName,
        'lastName': user.lastName,
        'email': user.email,
        'profession': user.profession,
        'country': user.country,
        'city': user.city,
        'originCity': user.originCity,
        'bio': user.bio,
        'interests': user.interests,
        'avatarColor': user.avatarColor,
        'avatarImage': user.avatarImage,
        'coverImage': user.coverImage,
        'joinedAt': user.joinedAt.toIso8601String(),
        'isEmailVerified': user.isEmailVerified,
        'isOfficial': user.isOfficial,
      };
}
