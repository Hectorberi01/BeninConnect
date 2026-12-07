import 'package:beninconnect/features/services/domain/entities/legal_status.dart';
import 'package:beninconnect/features/services/domain/entities/review_page.dart';
import 'package:beninconnect/features/services/domain/entities/service_offering.dart';
import 'package:beninconnect/features/services/domain/entities/verification_level.dart';

/// Fiche publique d'un prestataire.
class ProviderDetail {
  const ProviderDetail({
    required this.id,
    required this.displayName,
    required this.city,
    required this.serviceRadiusKm,
    required this.servesAtHome,
    required this.hasPremises,
    required this.legalStatus,
    required this.verificationLevel,
    required this.ratingAverage,
    required this.ratingCount,
    required this.isFavorite,
    required this.isMine,
    required this.hasRegulatedServices,
    required this.offerings,
    required this.reviews,
    this.bio,
    this.photoPath,
    this.medianResponseMinutes,
    this.phone,
    this.memberSince,
  });

  final String id;
  final String displayName;
  final String? bio;
  final String? photoPath;
  final String city;
  final int serviceRadiusKm;
  final bool servesAtHome;
  final bool hasPremises;
  final LegalStatus legalStatus;
  final VerificationLevel verificationLevel;
  final double ratingAverage;
  final int ratingCount;
  final int? medianResponseMinutes;

  /// Visible si public ou après acceptation d'une demande.
  final String? phone;
  final DateTime? memberSince;
  final bool isFavorite;
  final bool isMine;
  final bool hasRegulatedServices;
  final List<ServiceOffering> offerings;
  final ReviewPage reviews;
}
