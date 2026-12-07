import 'package:beninconnect/features/services/domain/entities/provider_document.dart';
import 'package:beninconnect/features/services/domain/entities/provider_input.dart';
import 'package:beninconnect/features/services/domain/entities/provider_status.dart';
import 'package:beninconnect/features/services/domain/entities/service_hidden_reason.dart';
import 'package:beninconnect/features/services/domain/entities/service_offering.dart';
import 'package:beninconnect/features/services/domain/entities/verification_level.dart';

/// Mon profil prestataire, avec mes offres et justificatifs.
class MyProvider {
  const MyProvider({
    required this.id,
    required this.profile,
    required this.status,
    required this.qualificationDeclared,
    required this.verificationLevel,
    required this.hiddenReason,
    required this.ratingAverage,
    required this.ratingCount,
    required this.currency,
    required this.offerings,
    required this.documents,
    this.reviewNote,
  });

  final String id;
  final ProviderInput profile;
  final ProviderStatus status;

  /// Message de l'équipe après vérification.
  final String? reviewNote;
  final bool qualificationDeclared;
  final VerificationLevel verificationLevel;
  final ServiceHiddenReason hiddenReason;
  final double ratingAverage;
  final int ratingCount;
  final String currency;
  final List<ServiceOffering> offerings;
  final List<ProviderDocument> documents;
}
