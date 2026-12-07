import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/services/domain/rules/provider_form_rules.dart';
import 'package:beninconnect/features/services/domain/rules/service_texts.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_text_field.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Étape 1 : photo, nom affiché, présentation.
class PresentationStep extends StatelessWidget {
  const PresentationStep({
    super.key,
    required this.name,
    required this.bio,
    required this.photoPath,
    required this.uploading,
    required this.onPhoto,
  });

  final TextEditingController name;
  final TextEditingController bio;
  final String? photoPath;
  final bool uploading;
  final VoidCallback onPhoto;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: AppAvatar(
            initials: ServiceTexts.initials(name.text.isEmpty ? '?' : name.text),
            color: context.colors.primary,
            imagePath: photoPath,
            size: 96,
            onTap: onPhoto,
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: AppButton(
            label: uploading ? 'Envoi…' : (photoPath == null ? 'Ajouter une photo' : 'Changer la photo'),
            kind: AppButtonKind.secondary,
            small: true,
            loading: uploading,
            onPressed: onPhoto,
          ),
        ),
        const SizedBox(height: 8),
        const MutedText(
          'Une photo de vous ou de votre travail. Sa localisation est retirée automatiquement.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: name,
          label: 'Nom affiché',
          hint: 'Votre nom ou celui de votre activité.',
          maxLength: ProviderFormRules.maxName,
          textCapitalization: TextCapitalization.words,
        ),
        AppTextField(
          controller: bio,
          label: 'Présentation',
          placeholder: 'Votre expérience, votre façon de travailler…',
          minLines: 4,
          maxLines: 8,
          maxLength: ProviderFormRules.maxBio,
          textCapitalization: TextCapitalization.sentences,
        ),
      ],
    );
  }
}
