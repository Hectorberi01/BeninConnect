import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:flutter/material.dart';

/// Données effacées avec le compte.
class ErasedDataList extends StatelessWidget {
  const ErasedDataList({super.key});

  static const _items = [
    "Votre profil, vos photos et vos centres d'intérêt",
    "Vos publications, commentaires et j'aime",
    'Vos conversations et messages',
    'Les communautés et événements que vous avez créés',
    'Vos adhésions, inscriptions et notifications',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      children: [
        for (final item in _items)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.cancel_outlined, size: 18, color: colors.textSecondary),
                const SizedBox(width: 8),
                Expanded(child: Text(item, style: AppTextStyles.body.copyWith(color: colors.text))),
              ],
            ),
          ),
      ],
    );
  }
}
