import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/text_link.dart';
import 'package:flutter/material.dart';

/// Titre de section avec lien d'action facultatif (« Voir tout »).
class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: AppTextStyles.h3.copyWith(color: context.colors.text)),
          ),
          if (actionLabel != null) TextLink(label: actionLabel!, onTap: onAction),
        ],
      ),
    );
  }
}
