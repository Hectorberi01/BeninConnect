import 'package:beninconnect/core/config/app_config.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/info_box.dart';
import 'package:beninconnect/shared/widgets/text_link.dart';
import 'package:flutter/material.dart';

/// Compte de démonstration (API de développement seulement).
class DemoAccountBox extends StatelessWidget {
  const DemoAccountBox({super.key, required this.onFill});

  final VoidCallback onFill;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.primaryDark;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: InfoBox(
        icon: Icons.science_outlined,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Compte de démonstration (API)', style: AppTextStyles.label.copyWith(color: color)),
            const SizedBox(height: 2),
            Text(
              '${AppConfig.demoEmail} · ${AppConfig.demoPassword}',
              style: AppTextStyles.caption.copyWith(color: color),
            ),
            const SizedBox(height: 4),
            TextLink(label: 'Remplir automatiquement', onTap: onFill),
          ],
        ),
      ),
    );
  }
}
