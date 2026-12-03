import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/communities/domain/entities/community_visibility.dart';

/// Conversion JSON → Community (DTO de l'API).
abstract final class CommunityModel {
  static Community fromJson(Map<String, Object?> json) => Community(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        category: json['category'] as String? ?? '',
        country: json['country'] as String? ?? '',
        city: json['city'] as String? ?? '',
        visibility: json['visibility'] == 'Private' ? CommunityVisibility.private : CommunityVisibility.public,
        coverImage: json['coverImage'] as String?,
        ownerId: json['ownerId'] as String? ?? '',
        moderatorIds: _strings(json['moderatorIds']),
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
        memberIds: _strings(json['memberIds']),
      );

  static List<Community> listFromJson(Object? json) =>
      (json as List<Object?>? ?? const []).cast<Map<String, Object?>>().map(fromJson).toList();

  static List<String> _strings(Object? value) =>
      value is List ? value.whereType<String>().toList() : const [];
}
