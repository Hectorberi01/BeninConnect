import 'package:beninconnect/features/communities/domain/entities/community_visibility.dart';

/// Communauté à créer.
class NewCommunity {
  const NewCommunity({
    required this.name,
    required this.description,
    required this.category,
    required this.country,
    required this.city,
    required this.visibility,
    required this.coverImage,
  });

  final String name;
  final String description;
  final String category;
  final String country;
  final String city;
  final CommunityVisibility visibility;
  final String? coverImage;
}
