import 'package:flutter/material.dart';

/// Message d'information avec un seul bouton « OK ».
abstract final class InfoDialog {
  static Future<void> show(BuildContext context, {required String title, required String message}) {
    return showAdaptiveDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog.adaptive(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('OK')),
        ],
      ),
    );
  }
}
