import 'package:beninconnect/features/notifications/domain/entities/push_payload.dart';

/// Notifications push du téléphone (Firebase).
abstract interface class PushRepository {
  /// Faux si Firebase n'est pas configuré pour cette version de l'app.
  bool get isAvailable;

  /// Autorisation demandée puis jeton du téléphone ; null si refusée.
  Future<String?> register();

  Stream<String> get tokenRefreshes;

  /// Push reçue app ouverte.
  Stream<PushPayload> get received;

  /// Push touchée (app en arrière-plan ou au premier plan).
  Stream<PushPayload> get opened;

  /// Push qui a lancé l'app.
  Future<PushPayload?> initialPayload();

  /// Bannière locale (app ouverte).
  Future<void> showLocal(PushPayload payload);

  Future<void> deleteToken();
}
