import 'package:beninconnect/core/theme/app_radius.dart';
import 'package:beninconnect/core/theme/app_shadows.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/notifications/domain/entities/app_notification.dart';
import 'package:beninconnect/features/notifications/presentation/pages/notifications/logic/notification_category_style.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Notification : icône de catégorie, titre, texte, date, pastille non lue, suppression.
class NotificationTile extends StatelessWidget {
  const NotificationTile({super.key, required this.notification, required this.onTap, required this.onDelete});

  final AppNotification notification;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final n = notification;
    return Semantics(
      button: true,
      hint: 'Appui long pour supprimer',
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onDelete,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: n.isRead ? colors.glassStrong : colors.primaryLight,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: colors.glassBorder),
            boxShadow: AppShadows.depth(colors),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.surface,
                  shape: BoxShape.circle,
                  boxShadow: AppShadows.depth(colors),
                ),
                child: Icon(NotificationCategoryStyle.iconOf(n.category), size: 20, color: colors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(n.title, style: AppTextStyles.label.copyWith(fontSize: 14, color: colors.text)),
                    const SizedBox(height: 2),
                    Text(
                      n.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(color: colors.text),
                    ),
                    const SizedBox(height: 2),
                    MutedText(DateFormatter.relative(n.createdAt)),
                  ],
                ),
              ),
              if (!n.isRead)
                Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(top: 4, left: 6),
                  decoration: BoxDecoration(color: colors.primary, shape: BoxShape.circle),
                ),
              IconButton(
                tooltip: 'Supprimer la notification',
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.close, size: 18, color: colors.textSecondary),
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
