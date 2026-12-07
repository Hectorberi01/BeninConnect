import 'package:beninconnect/features/voyages/domain/entities/delivery_code.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

/// Code de remise affiché une seule fois, avec partage.
abstract final class DeliveryCodeDialog {
  static Future<void> show(BuildContext context, DeliveryCode code) => showAdaptiveDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog.adaptive(
          title: Text('Code de remise : ${code.code}'),
          content: const Text(
            'Transmettez-le à votre destinataire. Il le donnera au voyageur à la réception du colis, pas avant. '
            'Ce code ne sera plus affiché.',
          ),
          actions: [
            TextButton(
              onPressed: () => SharePlus.instance.share(ShareParams(text: code.shareText)),
              child: const Text('Partager'),
            ),
            TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('OK')),
          ],
        ),
      );
}
