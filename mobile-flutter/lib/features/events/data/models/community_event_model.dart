import 'package:beninconnect/features/events/domain/entities/community_event.dart';
import 'package:beninconnect/features/events/domain/entities/new_event.dart';

abstract final class CommunityEventModel {
  static CommunityEvent fromJson(Map<String, Object?> json) => CommunityEvent(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        category: json['category'] as String? ?? '',
        city: json['city'] as String? ?? '',
        country: json['country'] as String? ?? '',
        address: json['address'] as String? ?? '',
        startsAt: DateTime.tryParse(json['startsAt'] as String? ?? '') ?? DateTime.now(),
        endsAt: DateTime.tryParse(json['endsAt'] as String? ?? '') ?? DateTime.now(),
        organizerId: json['organizerId'] as String? ?? '',
        participantIds: (json['participantIds'] as List<Object?>? ?? const []).whereType<String>().toList(),
        communityId: json['communityId'] as String?,
        imagePath: json['imagePath'] as String?,
        capacity: (json['capacity'] as num?)?.toInt(),
      );

  static List<CommunityEvent> listFromJson(Object? json) =>
      (json as List<Object?>? ?? const []).cast<Map<String, Object?>>().map(fromJson).toList();

  static Map<String, Object?> toJson(NewEvent e) => {
        'title': e.title.trim(),
        'description': e.description.trim(),
        'category': e.category,
        'city': e.city.trim(),
        'country': e.country.trim(),
        'address': e.address.trim(),
        'startsAt': e.startsAt.toUtc().toIso8601String(),
        'endsAt': e.endsAt.toUtc().toIso8601String(),
        'capacity': e.capacity,
        'communityId': e.communityId,
        'imagePath': e.imagePath,
      };
}
