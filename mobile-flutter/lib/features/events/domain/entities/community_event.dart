/// Événement organisé par un membre (dans une communauté ou non).
class CommunityEvent {
  const CommunityEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.city,
    required this.country,
    required this.address,
    required this.startsAt,
    required this.endsAt,
    required this.organizerId,
    required this.participantIds,
    this.communityId,
    this.imagePath,
    this.capacity,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final String city;
  final String country;
  final String address;
  final DateTime startsAt;
  final DateTime endsAt;
  final String organizerId;
  final List<String> participantIds;
  final String? communityId;
  final String? imagePath;

  /// Null : sans limite de places.
  final int? capacity;

  int get participantCount => participantIds.length;

  bool get isFull => capacity != null && participantCount >= capacity!;

  bool isParticipating(String userId) => participantIds.contains(userId);

  /// « Lyon, France ».
  String get location => [city, country].where((s) => s.isNotEmpty).join(', ');
}
