import 'package:beninconnect/features/media/domain/entities/capture_source.dart';
import 'package:beninconnect/features/messages/domain/entities/outgoing_file.dart';

/// Choix d'une pièce jointe sur l'appareil ; null si annulé.
abstract interface class AttachmentPickerRepository {
  Future<OutgoingFile?> pickPhoto(CaptureSource source);

  /// Lève une AppException au-delà de 20 Mo.
  Future<OutgoingFile?> pickPdf();
}
