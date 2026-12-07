import 'package:beninconnect/core/theme/app_radius.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:flutter/material.dart';

/// « Modifier le profil » (soi) ou « Envoyer un message », et le code QR.
class ProfileActionsRow extends StatelessWidget {
  const ProfileActionsRow({
    super.key,
    required this.isMe,
    required this.isOfficial,
    required this.onEdit,
    required this.onMessage,
    required this.onQr,
  });

  final bool isMe;
  final bool isOfficial;
  final VoidCallback onEdit;
  final VoidCallback onMessage;
  final VoidCallback onQr;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (label, icon, action) = isMe
        ? ('Modifier le profil', Icons.edit_outlined, onEdit)
        : isOfficial
            ? ('Nous écrire', Icons.support_agent, onMessage)
            : ('Envoyer un message', Icons.chat_bubble_outline, onMessage);
    return Row(
      children: [
        Expanded(child: AppButton(label: label, icon: icon, onPressed: action)),
        const SizedBox(width: 10),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: colors.border),
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
          child: IconButton(
            tooltip: 'Code QR du profil',
            onPressed: onQr,
            icon: Icon(Icons.qr_code_2, color: colors.primary),
          ),
        ),
      ],
    );
  }
}
