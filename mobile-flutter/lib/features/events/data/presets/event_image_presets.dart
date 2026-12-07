/// Images proposées pour un événement (embarquées, mêmes chemins que l'API).
abstract final class EventImagePresets {
  static final paths = [for (var i = 1; i <= 10; i++) 'Events/event_${i.toString().padLeft(2, '0')}.jpg'];
}
