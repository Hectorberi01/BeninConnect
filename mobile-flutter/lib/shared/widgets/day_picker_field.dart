import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:flutter/material.dart';

/// Jour choisi avec le sélecteur du système ; clearable : croix pour le retirer.
class DayPickerField extends StatelessWidget {
  const DayPickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.placeholder = 'Choisir une date',
    this.clearable = true,
    this.error,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final DateTime firstDate;
  final DateTime lastDate;
  final String placeholder;
  final bool clearable;
  final String? error;

  Future<void> _pick(BuildContext context) async {
    final current = value;
    final initial = current == null || current.isBefore(firstDate) || current.isAfter(lastDate) ? firstDate : current;
    final picked = await showDatePicker(context: context, initialDate: initial, firstDate: firstDate, lastDate: lastDate);
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final day = value;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.label.copyWith(color: colors.text)),
          const SizedBox(height: 6),
          Material(
            color: colors.surface,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: () => _pick(context),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: error == null ? colors.border : colors.error),
                ),
                child: Row(
                  children: [
                    Icon(Icons.event_outlined, size: 20, color: colors.textSecondary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        day == null ? placeholder : DateFormatter.capitalized(DateFormatter.longDate(day)),
                        style: AppTextStyles.body.copyWith(color: day == null ? colors.textSecondary : colors.text),
                      ),
                    ),
                    if (day != null && clearable)
                      IconButton(
                        tooltip: 'Retirer la date',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => onChanged(null),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (error case final message?)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(message, style: AppTextStyles.caption.copyWith(color: colors.error)),
            ),
        ],
      ),
    );
  }
}
