/// Jours de départ (dates sans heure, AAAA-MM-JJ côté API).
abstract final class TripDay {
  static const _months = ['janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.'];
  static const _weekdays = ['lun.', 'mar.', 'mer.', 'jeu.', 'ven.', 'sam.', 'dim.'];

  /// « sam. 12 déc. » (ou « sam. 12 déc. 2026 »).
  static String format(DateTime day, {bool withYear = false}) =>
      '${_weekdays[day.weekday - 1]} ${day.day} ${_months[day.month - 1]}${withYear ? ' ${day.year}' : ''}';

  /// « 12/12/2026 ».
  static String short(DateTime day) =>
      '${day.day.toString().padLeft(2, '0')}/${day.month.toString().padLeft(2, '0')}/${day.year}';

  static String toApi(DateTime day) =>
      '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

  /// « 2026-12-12 » → jour local ; null si absent ou invalide.
  static DateTime? parse(Object? value) {
    final parts = (value as String? ?? '').split('T').first.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    return y == null || m == null || d == null ? null : DateTime(y, m, d);
  }

  static DateTime today({DateTime? now}) {
    final n = now ?? DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }
}
