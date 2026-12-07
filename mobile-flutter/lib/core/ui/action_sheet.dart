import 'package:beninconnect/shared/models/sheet_action.dart';
import 'package:beninconnect/shared/widgets/action_sheet_view.dart';
import 'package:flutter/material.dart';

/// Feuille d'actions en bas de l'écran ; null si fermée sans choix.
abstract final class ActionSheet {
  static Future<T?> show<T>(
    BuildContext context, {
    required List<SheetAction<T>> actions,
    String? title,
    String? message,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      showDragHandle: true,
      useRootNavigator: true,
      builder: (sheetContext) => ActionSheetView<T>(
        title: title,
        message: message,
        actions: actions,
        onSelected: (value) => Navigator.of(sheetContext).pop(value),
      ),
    );
  }
}
