import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/app_updates/domain/entities/app_version_status.dart';
import 'package:beninconnect/features/app_updates/presentation/controllers/store_link.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Écran bloquant : la version installée n'est plus acceptée par l'API.
class UpdateRequiredView extends StatelessWidget {
  const UpdateRequiredView({super.key, required this.status});

  final AppVersionStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final latest = status.latestVersion;
    return Material(
      color: colors.background,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(color: colors.primary, shape: BoxShape.circle),
                  child: const Icon(Icons.system_update, size: 44, color: Colors.white),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Mettez à jour BéninConnect',
                textAlign: TextAlign.center,
                style: AppTextStyles.h2.copyWith(color: colors.text),
              ),
              const SizedBox(height: 16),
              MutedText(
                'Cette version n’est plus prise en charge. Installez '
                '${latest == null ? 'la dernière version' : 'la version $latest'} pour continuer à utiliser l’application.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              AppButton(label: 'Mettre à jour', icon: Icons.download, onPressed: () => StoreLink.open(status.storeUrl)),
              const SizedBox(height: 16),
              MutedText('Version installée : ${status.currentVersion}', textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
