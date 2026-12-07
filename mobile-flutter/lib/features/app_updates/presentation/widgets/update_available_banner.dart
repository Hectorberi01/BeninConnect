import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/app_updates/domain/entities/app_version_status.dart';
import 'package:beninconnect/features/app_updates/presentation/controllers/store_link.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Nouvelle version conseillée : bandeau discret en haut, fermable.
class UpdateAvailableBanner extends StatelessWidget {
  const UpdateAvailableBanner({super.key, required this.status, required this.onDismiss});

  final AppVersionStatus status;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final latest = status.latestVersion;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: Material(
          color: colors.surface,
          elevation: 3,
          shadowColor: colors.shadow.withValues(alpha: 0.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colors.border),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => StoreLink.open(status.storeUrl),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(color: colors.primaryLight, shape: BoxShape.circle),
                    child: Icon(Icons.system_update, size: 20, color: colors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          latest == null ? 'Nouvelle version disponible' : 'BéninConnect $latest est disponible',
                          style: AppTextStyles.label.copyWith(color: colors.text),
                        ),
                        const MutedText('Touchez pour mettre à jour'),
                      ],
                    ),
                  ),
                  IconButton(tooltip: 'Fermer', icon: Icon(Icons.close, color: colors.textSecondary), onPressed: onDismiss),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
