import 'package:beninconnect/features/services/domain/entities/verification_level.dart';

/// Prestataire dans une liste.
class ProviderCard {
  const ProviderCard({
    required this.id,
    required this.displayName,
    required this.city,
    required this.categoryName,
    required this.categoryIcon,
    required this.ratingAverage,
    required this.ratingCount,
    required this.currency,
    required this.verificationLevel,
    required this.servesAtHome,
    required this.hasPremises,
    required this.isFavorite,
    this.photoPath,
    this.priceFrom,
    this.distanceKm,
  });

  final String id;
  final String displayName;
  final String? photoPath;
  final String city;
  final String categoryName;
  final String categoryIcon;
  final double ratingAverage;
  final int ratingCount;
  final double? priceFrom;
  final String currency;
  final VerificationLevel verificationLevel;
  final bool servesAtHome;
  final bool hasPremises;

  /// Connue seulement si la recherche part d'une ville.
  final double? distanceKm;
  final bool isFavorite;
}
