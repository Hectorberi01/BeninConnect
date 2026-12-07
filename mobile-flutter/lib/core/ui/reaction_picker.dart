import 'package:beninconnect/shared/widgets/reaction_picker_view.dart';
import 'package:flutter/material.dart';

/// Choix d'une réaction ; null si fermé sans choix.
abstract final class ReactionPicker {
  static Future<String?> show(BuildContext context, {required String? current}) {
    return showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      useRootNavigator: true,
      builder: (sheetContext) => ReactionPickerView(
        current: current,
        onPicked: (emoji) => Navigator.of(sheetContext).pop(emoji),
      ),
    );
  }
}
