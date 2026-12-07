import 'package:beninconnect/features/account/domain/entities/privacy_settings.dart';
import 'package:beninconnect/features/settings/presentation/pages/settings/logic/privacy_state.dart';
import 'package:beninconnect/shared/widgets/switch_row.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Interrupteurs de confidentialité (ou leur état de chargement).
class PrivacySection extends StatelessWidget {
  const PrivacySection({super.key, required this.state, required this.onChanged});

  final PrivacyState state;
  final void Function(PrivacySettings Function(PrivacySettings current) edit) onChanged;

  @override
  Widget build(BuildContext context) {
    final settings = state.settings;
    if (settings == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: MutedText(
          state.failed ? 'Réglages de confidentialité indisponibles hors connexion.' : 'Chargement des réglages…',
        ),
      );
    }
    return Column(
      children: [
        SwitchRow(
          icon: Icons.visibility_off_outlined,
          label: 'Profil privé',
          description: "Bio, profession, villes et centres d'intérêt visibles seulement par les membres de vos "
              'communautés et vos contacts de discussion',
          value: settings.privateProfile,
          onChanged: (v) => onChanged((s) => s.copyWith(privateProfile: v)),
        ),
        SwitchRow(
          icon: Icons.place_outlined,
          label: 'Afficher ma ville',
          description: "Sinon, votre ville n'apparaît pas aux autres membres",
          value: settings.showCity,
          onChanged: (v) => onChanged((s) => s.copyWith(showCity: v)),
        ),
        SwitchRow(
          icon: Icons.chat_bubble_outline,
          label: 'Autoriser les messages',
          description: 'Désactivé : personne ne peut ouvrir de nouvelle discussion avec vous '
              '(les discussions en cours continuent)',
          value: settings.allowMessages,
          onChanged: (v) => onChanged((s) => s.copyWith(allowMessages: v)),
        ),
      ],
    );
  }
}
