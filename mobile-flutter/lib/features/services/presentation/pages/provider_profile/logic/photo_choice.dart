import 'package:beninconnect/core/ui/action_sheet.dart';
import 'package:beninconnect/features/media/domain/entities/capture_source.dart';
import 'package:beninconnect/shared/models/sheet_action.dart';
import 'package:flutter/material.dart';

/// Choix pour la photo de profil.
sealed class PhotoChoice {
  const PhotoChoice();
}

class PickPhoto extends PhotoChoice {
  const PickPhoto(this.source);

  final CaptureSource source;
}

class RemovePhoto extends PhotoChoice {
  const RemovePhoto();
}

/// Galerie, caméra et, s'il y a une photo, « Retirer » ; null si fermé.
abstract final class PhotoChoiceSheet {
  static Future<PhotoChoice?> show(BuildContext context, {required bool canRemove}) =>
      ActionSheet.show<PhotoChoice>(
        context,
        title: 'Photo de profil',
        actions: [
          const SheetAction(value: PickPhoto(CaptureSource.library), label: 'Choisir une photo', icon: Icons.photo_library_outlined),
          const SheetAction(value: PickPhoto(CaptureSource.camera), label: 'Prendre une photo', icon: Icons.photo_camera_outlined),
          if (canRemove)
            const SheetAction(value: RemovePhoto(), label: 'Retirer la photo', icon: Icons.delete_outline, destructive: true),
        ],
      );
}
