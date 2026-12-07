import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:flutter/material.dart';

/// Barre du bas : « Gérer mon espace » pour ma fiche, sinon Appeler et Demander un devis.
class ProviderActionBar extends StatelessWidget {
  const ProviderActionBar({super.key, required this.isMine, this.onManage, this.onCall, this.onQuote});

  final bool isMine;
  final VoidCallback? onManage;
  final VoidCallback? onCall;
  final VoidCallback? onQuote;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.paddingOf(context).bottom + 12),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border, width: 0.5)),
      ),
      child: isMine
          ? AppButton(label: 'Gérer mon espace prestataire', icon: Icons.settings_outlined, onPressed: onManage)
          : Row(
              children: [
                if (onCall != null) ...[
                  AppButton(label: 'Appeler', kind: AppButtonKind.secondary, icon: Icons.phone, onPressed: onCall),
                  const SizedBox(width: 10),
                ],
                if (onQuote != null)
                  Expanded(child: AppButton(label: 'Demander un devis', icon: Icons.outgoing_mail, onPressed: onQuote)),
              ],
            ),
    );
  }
}
