/// Type de pièce jointe (mêmes valeurs que l'API).
enum AttachmentKind { image, audio, file }

/// Pièce jointe privée d'un message (lien signé demandé à l'affichage).
class MessageAttachment {
  const MessageAttachment({
    required this.kind,
    required this.fileName,
    required this.contentType,
    required this.size,
    this.durationMs,
  });

  final AttachmentKind kind;
  final String fileName;
  final String contentType;
  final int size;

  /// Messages vocaux.
  final int? durationMs;
}
