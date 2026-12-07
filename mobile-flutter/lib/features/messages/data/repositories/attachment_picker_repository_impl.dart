import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/media/domain/entities/capture_source.dart';
import 'package:beninconnect/features/media/domain/repositories/media_picker_repository.dart';
import 'package:beninconnect/features/messages/domain/entities/outgoing_file.dart';
import 'package:beninconnect/features/messages/domain/repositories/attachment_picker_repository.dart';
import 'package:beninconnect/features/messages/domain/rules/message_rules.dart';
import 'package:file_picker/file_picker.dart';

class AttachmentPickerRepositoryImpl implements AttachmentPickerRepository {
  AttachmentPickerRepositoryImpl(this._media);

  final MediaPickerRepository _media;

  @override
  Future<OutgoingFile?> pickPhoto(CaptureSource source) async {
    final photo = source == CaptureSource.camera ? await _media.takePhoto() : (await _media.pickPhotos(limit: 1)).firstOrNull;
    if (photo == null) return null;
    return OutgoingFile(path: photo.path, name: photo.fileName, mimeType: photo.mimeType);
  }

  @override
  Future<OutgoingFile?> pickPdf() async {
    final file = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: const ['pdf']);
    final path = file?.path;
    if (file == null || path == null) return null;
    if ((await file.length() ?? 0) > MessageRules.maxAttachmentBytes) {
      throw const AppException('Le fichier ne doit pas dépasser 20 Mo.');
    }
    return OutgoingFile(path: path, name: file.name, mimeType: 'application/pdf');
  }
}
