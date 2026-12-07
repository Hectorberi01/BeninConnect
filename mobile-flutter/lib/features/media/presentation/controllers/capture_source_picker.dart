import 'package:beninconnect/core/ui/action_sheet.dart';
import 'package:beninconnect/features/media/domain/entities/capture_source.dart';
import 'package:beninconnect/shared/models/sheet_action.dart';
import 'package:flutter/material.dart';

/// « Choisir dans la galerie » ou « Prendre une photo / vidéo ».
abstract final class CaptureSourcePicker {
  static Future<CaptureSource?> show(BuildContext context, {required String title, bool video = false}) {
    return ActionSheet.show<CaptureSource>(
      context,
      title: title,
      actions: [
        const SheetAction(value: CaptureSource.library, label: 'Choisir dans la galerie', icon: Icons.photo_library_outlined),
        SheetAction(
          value: CaptureSource.camera,
          label: video ? 'Filmer une vidéo' : 'Prendre une photo',
          icon: video ? Icons.videocam_outlined : Icons.photo_camera_outlined,
        ),
      ],
    );
  }
}
