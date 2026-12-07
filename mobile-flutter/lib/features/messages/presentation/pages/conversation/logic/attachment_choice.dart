import 'package:beninconnect/core/ui/action_sheet.dart';
import 'package:beninconnect/shared/models/sheet_action.dart';
import 'package:flutter/material.dart';

/// Pièce jointe proposée par le trombone.
enum AttachmentChoice { library, camera, pdf }

abstract final class AttachmentChoiceSheet {
  static Future<AttachmentChoice?> show(BuildContext context) => ActionSheet.show<AttachmentChoice>(
        context,
        title: 'Envoyer',
        actions: const [
          SheetAction(value: AttachmentChoice.library, label: 'Photo de la galerie', icon: Icons.photo_library_outlined),
          SheetAction(value: AttachmentChoice.camera, label: 'Prendre une photo', icon: Icons.photo_camera_outlined),
          SheetAction(value: AttachmentChoice.pdf, label: 'Document PDF', icon: Icons.picture_as_pdf_outlined),
        ],
      );
}
