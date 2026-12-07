import 'package:beninconnect/core/theme/app_radius.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/ui/action_sheet.dart';
import 'package:beninconnect/shared/models/select_option.dart';
import 'package:beninconnect/shared/models/sheet_action.dart';
import 'package:flutter/material.dart';

/// Champ de sélection : la liste s'ouvre en bas de l'écran.
class SelectField<T> extends StatelessWidget {
  const SelectField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.placeholder = 'Choisir…',
    this.error,
  });

  final String label;
  final T value;
  final List<SelectOption<T>> options;
  final ValueChanged<T> onChanged;
  final String placeholder;
  final String? error;

  Future<void> _open(BuildContext context) async {
    final index = await ActionSheet.show<int>(
      context,
      title: label,
      actions: [
        for (var i = 0; i < options.length; i++)
          SheetAction(
            value: i,
            label: options[i].label,
            description: options[i].description,
            selected: options[i].value == value,
          ),
      ],
    );
    if (index != null) onChanged(options[index].value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final current = options.where((o) => o.value == value).firstOrNull;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.label.copyWith(color: colors.text)),
          const SizedBox(height: 6),
          Semantics(
            button: true,
            label: '$label : ${current?.label ?? placeholder}',
            child: GestureDetector(
              onTap: () => _open(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: colors.glassStrong,
                  borderRadius: BorderRadius.circular(AppRadius.control),
                  border: Border.all(color: error != null ? colors.error : colors.glassBorder, width: 1.2),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        current?.label ?? placeholder,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body.copyWith(color: current == null ? colors.textSecondary : colors.text),
                      ),
                    ),
                    Icon(Icons.expand_more, color: colors.textSecondary),
                  ],
                ),
              ),
            ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(error!, style: AppTextStyles.caption.copyWith(color: colors.error)),
            ),
        ],
      ),
    );
  }
}
