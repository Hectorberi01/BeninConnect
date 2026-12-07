import 'package:beninconnect/features/messages/domain/entities/message.dart';
import 'package:beninconnect/features/messages/domain/rules/message_rules.dart';
import 'package:flutter/material.dart';

/// Action de l'appui long sur un message.
enum MessageAction {
  reply('Répondre', Icons.reply),
  edit('Modifier', Icons.edit_outlined),
  delete('Supprimer', Icons.delete_outline);

  const MessageAction(this.label, this.icon);

  final String label;
  final IconData icon;

  /// Répondre (si la discussion est ouverte) ; pour mes messages : Modifier (15 min) et Supprimer.
  static List<MessageAction> availableFor(Message message, {required String me, required bool locked, DateTime? now}) {
    if (message.isDeleted) return const [];
    return [
      if (!locked) reply,
      if (MessageRules.canEdit(message, me, now: now)) edit,
      if (message.senderId == me) delete,
    ];
  }
}
