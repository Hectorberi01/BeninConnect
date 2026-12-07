import 'package:beninconnect/features/services/domain/entities/document_kind.dart';
import 'package:beninconnect/features/services/domain/entities/local_document.dart';
import 'package:beninconnect/features/services/domain/entities/provider_document.dart';
import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';

class UploadProviderDocument {
  const UploadProviderDocument(this._r);

  final ServicesRepository _r;

  Future<ProviderDocument> call(DocumentKind kind, LocalDocument file) => _r.uploadDocument(kind, file);
}
