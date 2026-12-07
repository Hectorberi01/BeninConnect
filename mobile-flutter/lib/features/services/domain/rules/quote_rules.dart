/// Demande de devis et avis.
abstract final class QuoteRules {
  static const minMessage = 10;
  static const maxMessage = 2000;
  static const maxReply = 1000;

  static bool messageValid(String message) => message.trim().length >= minMessage;

  /// Une date passée est refusée (aujourd'hui accepté).
  static bool dateValid(DateTime? date, {DateTime? now}) {
    if (date == null) return true;
    final today = now ?? DateTime.now();
    return !DateTime(date.year, date.month, date.day).isBefore(DateTime(today.year, today.month, today.day));
  }
}
