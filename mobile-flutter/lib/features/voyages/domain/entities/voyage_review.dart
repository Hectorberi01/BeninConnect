import 'package:beninconnect/features/voyages/domain/entities/voyage_person.dart';

/// Avis laissé après une livraison.
class VoyageReview {
  const VoyageReview({
    required this.id,
    required this.author,
    required this.rating,
    required this.createdAt,
    required this.aboutTraveler,
    this.comment,
  });

  final String id;
  final VoyagePerson author;
  final int rating;
  final String? comment;
  final DateTime createdAt;

  /// Avis d'un expéditeur sur le voyageur.
  final bool aboutTraveler;
}
