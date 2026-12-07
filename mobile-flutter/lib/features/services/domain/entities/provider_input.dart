import 'package:beninconnect/features/services/domain/entities/contact_preference.dart';
import 'package:beninconnect/features/services/domain/entities/legal_status.dart';

/// Profil saisi par le prestataire.
class ProviderInput {
  const ProviderInput({
    required this.displayName,
    required this.contactPreference,
    required this.legalStatus,
    required this.country,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.serviceRadiusKm,
    required this.servesAtHome,
    required this.hasPremises,
    this.bio,
    this.photoPath,
    this.phone,
    this.phoneIsPublic = false,
    this.siret,
    this.ifu,
    this.postalCode,
  });

  final String displayName;
  final String? bio;
  final String? photoPath;
  final String? phone;
  final bool phoneIsPublic;
  final ContactPreference contactPreference;
  final LegalStatus legalStatus;
  final String? siret;
  final String? ifu;

  /// Code à 2 lettres.
  final String country;
  final String city;
  final String? postalCode;
  final double latitude;
  final double longitude;
  final int serviceRadiusKm;
  final bool servesAtHome;
  final bool hasPremises;
}
