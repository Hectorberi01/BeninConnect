import 'package:beninconnect/features/messages/domain/entities/conversation_summary.dart';
import 'package:beninconnect/features/messages/domain/entities/message.dart';
import 'package:beninconnect/shared/models/load_status.dart';

/// État de la page de discussion.
class ConversationState {
  const ConversationState({
    this.status = LoadStatus.loading,
    this.summary,
    this.messages = const [],
    this.isBlockedByMe = false,
    this.editing,
    this.replying,
    this.isSending = false,
    this.uploadProgress,
    this.errorMessage,
  });

  final LoadStatus status;
  final ConversationSummary? summary;

  /// Du plus ancien au plus récent.
  final List<Message> messages;
  final bool isBlockedByMe;
  final Message? editing;
  final Message? replying;
  final bool isSending;

  /// Envoi d'une pièce jointe (0 à 1) ; null hors envoi.
  final double? uploadProgress;
  final String? errorMessage;

  /// Blocage dans un sens ou dans l'autre : plus de nouveaux messages.
  bool get isLocked => (summary?.isBlocked ?? false) || isBlockedByMe;

  ConversationState copyWith({
    LoadStatus? status,
    ConversationSummary? summary,
    List<Message>? messages,
    bool? isBlockedByMe,
    Message? Function()? editing,
    Message? Function()? replying,
    bool? isSending,
    double? Function()? uploadProgress,
    String? errorMessage,
  }) {
    return ConversationState(
      status: status ?? this.status,
      summary: summary ?? this.summary,
      messages: messages ?? this.messages,
      isBlockedByMe: isBlockedByMe ?? this.isBlockedByMe,
      editing: editing == null ? this.editing : editing(),
      replying: replying == null ? this.replying : replying(),
      isSending: isSending ?? this.isSending,
      uploadProgress: uploadProgress == null ? this.uploadProgress : uploadProgress(),
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
