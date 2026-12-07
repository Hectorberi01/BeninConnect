import 'package:beninconnect/features/services/domain/entities/local_document.dart';

/// Justificatif choisi sur l'appareil ; null si annulé.
abstract interface class DocumentPickerRepository {
  Future<LocalDocument?> pickPhoto();

  Future<LocalDocument?> pickPdf();
}
