import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/services/domain/entities/contact_preference.dart';
import 'package:beninconnect/features/services/domain/entities/legal_status.dart';
import 'package:beninconnect/features/services/domain/rules/provider_form_rules.dart';
import 'package:beninconnect/features/services/presentation/controllers/service_providers.dart';
import 'package:beninconnect/shared/models/select_option.dart';
import 'package:beninconnect/shared/widgets/app_checkbox.dart';
import 'package:beninconnect/shared/widgets/app_text_field.dart';
import 'package:beninconnect/shared/widgets/notice_box.dart';
import 'package:beninconnect/shared/widgets/segmented_control.dart';
import 'package:beninconnect/shared/widgets/select_field.dart';
import 'package:beninconnect/shared/widgets/switch_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Étape 3 : contact, téléphone, statut, SIRET ou IFU, déclaration sur l'honneur.
class ContactStep extends ConsumerWidget {
  const ContactStep({
    super.key,
    required this.phone,
    required this.siret,
    required this.ifu,
    required this.countryCode,
    required this.contact,
    required this.phonePublic,
    required this.legal,
    required this.declared,
    required this.onContact,
    required this.onPhonePublic,
    required this.onLegal,
    required this.onDeclared,
  });

  final TextEditingController phone;
  final TextEditingController siret;
  final TextEditingController ifu;
  final String? countryCode;
  final ContactPreference contact;
  final bool phonePublic;
  final LegalStatus legal;
  final bool declared;
  final ValueChanged<ContactPreference> onContact;
  final ValueChanged<bool> onPhonePublic;
  final ValueChanged<LegalStatus> onLegal;
  final ValueChanged<bool> onDeclared;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(servicesInfoProvider).value;
    final pro = legal != LegalStatus.individual;
    final benin = countryCode == 'BJ';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Comment préférez-vous être contacté ?',
          style: AppTextStyles.label.copyWith(color: context.colors.text),
        ),
        const SizedBox(height: 6),
        SegmentedControl<ContactPreference>(
          value: contact,
          options: [for (final c in ContactPreference.values) SelectOption(value: c, label: c.label)],
          onChanged: onContact,
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: phone,
          label: contact == ContactPreference.inApp ? 'Téléphone (facultatif)' : 'Téléphone',
          placeholder: '+33 6… ou +229…',
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          inputFormatters: [
            TextInputFormatter.withFunction(
              (old, value) => value.copyWith(text: ProviderFormRules.cleanPhone(value.text)),
            ),
          ],
        ),
        if (phone.text.trim().isNotEmpty)
          SwitchRow(
            icon: Icons.visibility_outlined,
            label: 'Afficher mon numéro à tous',
            description: 'Sinon, il n’est donné qu’après acceptation d’une demande.',
            value: phonePublic,
            onChanged: onPhonePublic,
          ),
        const SizedBox(height: 12),
        SelectField<LegalStatus>(
          label: 'Statut',
          value: legal,
          options: [for (final s in LegalStatus.values) SelectOption(value: s, label: s.label)],
          onChanged: onLegal,
        ),
        if (pro && !benin)
          AppTextField(
            controller: siret,
            label: 'SIRET (facultatif)',
            hint: 'Requis pour le badge « Pro vérifié ».',
            keyboardType: TextInputType.number,
            maxLength: 17,
          ),
        if (pro && benin)
          AppTextField(
            controller: ifu,
            label: 'IFU (facultatif)',
            hint: 'Requis pour le badge « Pro vérifié ».',
            maxLength: 20,
          ),
        const SizedBox(height: 8),
        AppCheckbox(
          checked: declared,
          onChanged: onDeclared,
          label: 'Je déclare sur l’honneur disposer des diplômes ou autorisations exigés pour les métiers '
              'réglementés que je propose.',
        ),
        if (info != null)
          NoticeBox(
            icon: Icons.description_outlined,
            text: '${info.taxNotice} (${info.taxLinks.map((l) => l.label).join(', ')})',
          ),
      ],
    );
  }
}
