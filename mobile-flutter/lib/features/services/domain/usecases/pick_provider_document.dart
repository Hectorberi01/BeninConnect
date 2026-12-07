import 'package:beninconnect/features/services/domain/entities/local_document.dart';
import 'package:beninconnect/features/services/domain/repositories/document_picker_repository.dart';

/// Justificatif : photo du document ou PDF ; null si annulé.
class PickProviderDocument {
  const PickProviderDocument(this._picker);

  final DocumentPickerRepository _picker;

  Future<LocalDocument?> call({required bool pdf}) => pdf ? _picker.pickPdf() : _picker.pickPhoto();
}
