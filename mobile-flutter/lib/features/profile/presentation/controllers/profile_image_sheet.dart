import 'package:beninconnect/core/ui/action_sheet.dart';
import 'package:beninconnect/features/profile/presentation/controllers/profile_image_kind.dart';
import 'package:beninconnect/shared/models/sheet_action.dart';
import 'package:flutter/material.dart';

/// Voir, remplacer ou retirer la photo de profil / de couverture.
abstract final class ProfileImageSheet {
  static Future<ProfileImageAction?> show(
    BuildContext context,
    ProfileImageKind kind, {
    required bool hasImage,
    bool canView = true,
    bool withPresets = false,
  }) {
    return ActionSheet.show<ProfileImageAction>(
      context,
      title: kind.title,
      actions: [
        if (hasImage && canView)
          const SheetAction(value: ProfileImageAction.view, label: 'Voir la photo', icon: Icons.visibility_outlined),
        const SheetAction(
          value: ProfileImageAction.library,
          label: 'Choisir dans la galerie',
          icon: Icons.photo_library_outlined,
        ),
        const SheetAction(value: ProfileImageAction.camera, label: 'Prendre une photo', icon: Icons.photo_camera_outlined),
        if (withPresets)
          const SheetAction(
            value: ProfileImageAction.presets,
            label: 'Couvertures BéninConnect',
            icon: Icons.collections_outlined,
          ),
        if (hasImage)
          const SheetAction(
            value: ProfileImageAction.remove,
            label: 'Retirer la photo',
            icon: Icons.delete_outline,
            destructive: true,
          ),
      ],
    );
  }
}
