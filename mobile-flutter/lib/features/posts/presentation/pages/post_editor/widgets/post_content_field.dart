import 'package:beninconnect/core/theme/app_radius.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/posts/domain/entities/post_rules.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Zone de texte de la publication et compteur de caractères.
class PostContentField extends StatelessWidget {
  const PostContentField({super.key, required this.controller, required this.firstName});

  final TextEditingController controller;
  final String firstName;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final length = controller.text.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        TextField(
          controller: controller,
          autofocus: true,
          minLines: 6,
          maxLines: 14,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          style: AppTextStyles.body.copyWith(fontSize: 16, color: colors.text),
          decoration: InputDecoration(
            hintText: 'Quoi de neuf, $firstName ? (@ pour mentionner, # pour un sujet)',
            hintStyle: AppTextStyles.body.copyWith(color: colors.textSecondary),
            filled: true,
            fillColor: colors.surface,
            contentPadding: const EdgeInsets.all(14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.control),
              borderSide: BorderSide(color: colors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.control),
              borderSide: BorderSide(color: colors.border),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 12),
          child: MutedText(
            '$length / ${PostRules.maxLength}',
            color: length > PostRules.maxLength ? colors.error : null,
          ),
        ),
      ],
    );
  }
}
