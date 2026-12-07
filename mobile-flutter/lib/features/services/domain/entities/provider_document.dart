import 'package:beninconnect/features/services/domain/entities/document_kind.dart';
import 'package:beninconnect/features/services/domain/entities/document_status.dart';

/// Justificatif envoyé (vu seulement par l'équipe).
class ProviderDocument {
  const ProviderDocument({
    required this.id,
    required this.kind,
    required this.originalName,
    required this.status,
    required this.uploadedAt,
    this.reviewNote,
  });

  final String id;
  final DocumentKind kind;
  final String originalName;
  final DocumentStatus status;
  final String? reviewNote;
  final DateTime uploadedAt;
}
