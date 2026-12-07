import 'package:beninconnect/features/messages/presentation/pages/conversation/logic/message_action.dart';

/// Choix fait dans la feuille d'un message : une réaction ou une action.
sealed class MessageSheetResult {
  const MessageSheetResult();
}

class ReactionChosen extends MessageSheetResult {
  const ReactionChosen(this.emoji);
  final String emoji;
}

class ActionChosen extends MessageSheetResult {
  const ActionChosen(this.action);
  final MessageAction action;
}
