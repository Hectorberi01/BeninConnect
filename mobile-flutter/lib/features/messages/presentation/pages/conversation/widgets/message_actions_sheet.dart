import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/logic/message_action.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/logic/message_sheet_result.dart';
import 'package:beninconnect/shared/widgets/reaction_picker_view.dart';
import 'package:flutter/material.dart';

/// Appui long sur un message : réactions puis actions.
class MessageActionsSheet extends StatelessWidget {
  const MessageActionsSheet({
    super.key,
    required this.currentReaction,
    required this.actions,
    required this.onSelected,
  });

  static Future<MessageSheetResult?> show(
    BuildContext context, {
    required String? currentReaction,
    required List<MessageAction> actions,
  }) {
    return showModalBottomSheet<MessageSheetResult>(
      context: context,
      showDragHandle: true,
      useRootNavigator: true,
      builder: (sheetContext) => MessageActionsSheet(
        currentReaction: currentReaction,
        actions: actions,
        onSelected: (result) => Navigator.of(sheetContext).pop(result),
      ),
    );
  }

  final String? currentReaction;
  final List<MessageAction> actions;
  final ValueChanged<MessageSheetResult> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ReactionPickerView(current: currentReaction, onPicked: (emoji) => onSelected(ReactionChosen(emoji))),
        if (actions.isNotEmpty) Divider(height: 1, color: colors.border),
        for (final action in actions)
          ListTile(
            leading: Icon(action.icon, color: action == MessageAction.delete ? colors.error : colors.text),
            title: Text(
              action.label,
              style: AppTextStyles.body.copyWith(color: action == MessageAction.delete ? colors.error : colors.text),
            ),
            onTap: () => onSelected(ActionChosen(action)),
          ),
        SizedBox(height: MediaQuery.paddingOf(context).bottom + 8),
      ],
    );
  }
}
