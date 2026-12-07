import 'package:beninconnect/core/theme/app_radius.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:flutter/material.dart';

/// Date et heure de début, choisies avec les sélecteurs du système.
class EventSchedulePicker extends StatelessWidget {
  const EventSchedulePicker({
    super.key,
    required this.startsAt,
    required this.onDate,
    required this.onTime,
    this.error,
  });

  final DateTime startsAt;
  final ValueChanged<DateTime> onDate;
  final void Function(int hour, int minute) onTime;
  final String? error;

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: startsAt.isBefore(now) ? now : startsAt,
      firstDate: now,
      lastDate: now.add(const Duration(days: 730)),
      locale: const Locale('fr'),
    );
    if (day != null) onDate(day);
  }

  Future<void> _pickTime(BuildContext context) async {
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(startsAt));
    if (time != null) onTime(time.hour, time.minute);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget field(String label, String value, IconData icon, VoidCallback onTap) => Expanded(
          child: Semantics(
            button: true,
            label: '$label : $value',
            child: GestureDetector(
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyles.label.copyWith(color: colors.text)),
                  const SizedBox(height: 6),
                  Container(
                    height: 50,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      border: Border.all(color: error == null ? colors.border : colors.error),
                    ),
                    child: Row(
                      children: [
                        Icon(icon, size: 20, color: colors.textSecondary),
                        const SizedBox(width: 10),
                        Expanded(child: Text(value, style: AppTextStyles.body.copyWith(color: colors.text))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              field('Date', DateFormatter.shortDate(startsAt), Icons.calendar_today_outlined, () => _pickDate(context)),
              const SizedBox(width: 12),
              field('Heure', DateFormatter.clock(startsAt), Icons.schedule, () => _pickTime(context)),
            ],
          ),
          if (error case final error?)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(error, style: AppTextStyles.caption.copyWith(color: colors.error)),
            ),
        ],
      ),
    );
  }
}
