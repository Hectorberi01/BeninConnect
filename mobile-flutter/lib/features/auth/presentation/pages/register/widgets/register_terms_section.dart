import 'package:beninconnect/core/config/app_config.dart';
import 'package:beninconnect/core/utils/external_links.dart';
import 'package:beninconnect/shared/widgets/app_checkbox.dart';
import 'package:beninconnect/shared/widgets/text_link.dart';
import 'package:flutter/material.dart';

/// Acceptation des conditions et liens vers les pages légales.
class RegisterTermsSection extends StatelessWidget {
  const RegisterTermsSection({
    super.key,
    required this.accepted,
    required this.onChanged,
    this.error,
  });

  final bool accepted;
  final ValueChanged<bool> onChanged;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCheckbox(
          checked: accepted,
          onChanged: onChanged,
          error: error,
          label: "J'accepte les conditions d'utilisation (aucune tolérance pour les contenus "
              'abusifs) et la politique de confidentialité.',
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Wrap(
            spacing: 16,
            children: [
              TextLink(
                label: "Conditions d'utilisation",
                onTap: () => ExternalLinks.open(AppConfig.termsUrl),
              ),
              TextLink(
                label: 'Confidentialité',
                onTap: () => ExternalLinks.open(AppConfig.privacyUrl),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
