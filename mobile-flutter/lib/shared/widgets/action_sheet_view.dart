import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/models/sheet_action.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Contenu d'une feuille d'actions : titre, message et choix.
class ActionSheetView<T> extends StatelessWidget {
  const ActionSheetView({
    super.key,
    required this.actions,
    required this.onSelected,
    this.title,
    this.message,
  });

  final String? title;
  final String? message;
  final List<SheetAction<T>> actions;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
              child: Text(title!, style: AppTextStyles.h3.copyWith(color: colors.text)),
            ),
          if (message != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: MutedText(message!),
            ),
          for (final action in actions)
            ListTile(
              leading: action.icon == null
                  ? null
                  : Icon(action.icon, color: action.destructive ? colors.error : colors.text),
              title: Text(
                action.label,
                style: AppTextStyles.body.copyWith(
                  color: action.destructive ? colors.error : action.selected ? colors.primary : colors.text,
                  fontWeight: action.selected ? FontWeight.w600 : null,
                ),
              ),
              subtitle: action.description == null ? null : MutedText(action.description!),
              trailing: action.selected ? Icon(Icons.check, color: colors.primary) : null,
              onTap: () => onSelected(action.value),
            ),
        ],
      ),
    );
  }
}
