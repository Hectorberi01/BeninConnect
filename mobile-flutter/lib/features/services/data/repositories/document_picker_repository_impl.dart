import 'package:beninconnect/features/media/domain/entities/capture_source.dart';
import 'package:beninconnect/features/messages/domain/entities/outgoing_file.dart';
import 'package:beninconnect/features/messages/domain/repositories/attachment_picker_repository.dart';
import 'package:beninconnect/features/services/domain/entities/local_document.dart';
import 'package:beninconnect/features/services/domain/repositories/document_picker_repository.dart';

/// Reprend le sélecteur de pièces jointes de la messagerie (photo, PDF de 20 Mo au plus).
class DocumentPickerRepositoryImpl implements DocumentPickerRepository {
  DocumentPickerRepositoryImpl(this._attachments);

  final AttachmentPickerRepository _attachments;

  @override
  Future<LocalDocument?> pickPhoto() async => _toDocument(await _attachments.pickPhoto(CaptureSource.library));

  @override
  Future<LocalDocument?> pickPdf() async => _toDocument(await _attachments.pickPdf());

  LocalDocument? _toDocument(OutgoingFile? file) =>
      file == null ? null : LocalDocument(path: file.path, name: file.name, mimeType: file.mimeType);
}
