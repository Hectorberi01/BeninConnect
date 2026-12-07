import 'package:beninconnect/features/services/domain/entities/service_request_status.dart';

/// Demande de devis, vue du client ou du prestataire.
class ServiceRequestItem {
  const ServiceRequestItem({
    required this.id,
    required this.status,
    required this.offeringTitle,
    required this.providerId,
    required this.providerName,
    required this.clientName,
    required this.message,
    required this.createdAt,
    required this.isProvider,
    required this.canReview,
    this.providerPhoto,
    this.preferredDate,
    this.city,
    this.conversationId,
    this.declineReason,
    this.providerPhone,
  });

  final String id;
  final ServiceRequestStatus status;
  final String offeringTitle;
  final String providerId;
  final String providerName;
  final String? providerPhoto;
  final String clientName;
  final String message;
  final DateTime? preferredDate;
  final String? city;
  final String? conversationId;
  final String? declineReason;
  final DateTime createdAt;

  /// Donné au client après acceptation.
  final String? providerPhone;

  /// Vrai si je suis le prestataire de la demande.
  final bool isProvider;
  final bool canReview;

  bool get isOpen => status == ServiceRequestStatus.sent || status == ServiceRequestStatus.viewed;

  /// Nom de l'autre partie.
  String get otherName => isProvider ? clientName : providerName;
}
