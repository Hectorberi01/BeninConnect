/// Événement à créer.
class NewEvent {
  const NewEvent({
    required this.title,
    required this.description,
    required this.category,
    required this.city,
    required this.country,
    required this.address,
    required this.startsAt,
    required this.endsAt,
    this.capacity,
    this.communityId,
    this.imagePath,
  });

  final String title;
  final String description;
  final String category;
  final String city;
  final String country;
  final String address;
  final DateTime startsAt;
  final DateTime endsAt;
  final int? capacity;
  final String? communityId;
  final String? imagePath;
}
