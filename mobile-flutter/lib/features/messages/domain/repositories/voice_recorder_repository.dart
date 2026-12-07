import 'package:beninconnect/features/messages/domain/entities/outgoing_file.dart';

/// Enregistrement d'un message vocal (AAC .m4a).
abstract interface class VoiceRecorderRepository {
  /// Faux si l'accès au micro est refusé.
  Future<bool> start();

  /// Fichier enregistré ; null s'il est trop court.
  Future<OutgoingFile?> stop(Duration elapsed);

  Future<void> cancel();

  Future<void> dispose();
}
