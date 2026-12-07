/// Formats de date en français, indépendants de la langue de l'appareil.
abstract final class DateFormatter {
  static const _shortMonths = [
    'janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin',
    'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.',
  ];

  /// « À l'instant », « Il y a 5 min », « Hier », « 3 déc. ».
  static String relative(DateTime date, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final minutes = current.difference(date).inSeconds / 60;
    if (minutes < 1) return "À l'instant";
    if (minutes < 60) return 'Il y a ${minutes.floor()} min';
    if (minutes < 1440) return 'Il y a ${(minutes / 60).floor()} h';
    if (minutes < 2880) return 'Hier';
    if (minutes < 10080) return 'Il y a ${(minutes / 1440).floor()} j';
    return shortDate(date, now: current);
  }

  /// Date courte des commentaires : « 35 min », « 2 h », « 3 j », « 2 sem ».
  static String compact(DateTime date, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final minutes = current.difference(date).inSeconds / 60;
    if (minutes < 1) return 'maintenant';
    if (minutes < 60) return '${minutes.floor()} min';
    if (minutes < 1440) return '${(minutes / 60).floor()} h';
    if (minutes < 10080) return '${(minutes / 1440).floor()} j';
    if (minutes < 40320) return '${(minutes / 10080).floor()} sem';
    return shortDate(date, now: current);
  }

  static String shortDate(DateTime date, {DateTime? now}) {
    final local = date.toLocal();
    final base = '${local.day} ${_shortMonths[local.month - 1]}';
    return local.year == (now ?? DateTime.now()).year ? base : '$base ${local.year}';
  }

  static const _longMonths = [
    'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
    'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre',
  ];
  static const _days = ['lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi', 'dimanche'];

  /// « mardi 3 décembre 2026 ».
  static String longDate(DateTime date) {
    final local = date.toLocal();
    return '${_days[local.weekday - 1]} ${local.day} ${_longMonths[local.month - 1]} ${local.year}';
  }

  /// « 14:05 ».
  static String clock(DateTime date) {
    final local = date.toLocal();
    return '${_two(local.hour)}:${_two(local.minute)}';
  }

  /// Liste des discussions : heure du jour, « Hier », jour de la semaine, puis jj/mm/aa.
  static String chatTime(DateTime date, {DateTime? now}) {
    final local = date.toLocal();
    final current = (now ?? DateTime.now()).toLocal();
    final days = _dayIndex(current) - _dayIndex(local);
    if (days == 0) return clock(local);
    if (days == 1) return 'Hier';
    if (days < 7) return _capitalize(_days[local.weekday - 1]);
    return '${_two(local.day)}/${_two(local.month)}/${_two(local.year % 100)}';
  }

  /// Séparateur de jour dans une discussion.
  static String dayLabel(DateTime date, {DateTime? now}) {
    final local = date.toLocal();
    final days = _dayIndex((now ?? DateTime.now()).toLocal()) - _dayIndex(local);
    if (days == 0) return "Aujourd'hui";
    if (days == 1) return 'Hier';
    return _capitalize(longDate(local));
  }

  static int _dayIndex(DateTime d) => DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ 86400000;

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String _capitalize(String s) => s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  /// Première lettre en majuscule.
  static String capitalized(String s) => _capitalize(s);

  /// « 3 décembre ».
  static String dayMonth(DateTime date) {
    final local = date.toLocal();
    return '${local.day} ${_longMonths[local.month - 1]}';
  }

  /// « DÉC » (pastille de date).
  static String monthBadge(DateTime date) =>
      _shortMonths[date.toLocal().month - 1].replaceAll('.', '').toUpperCase();

  /// « mars 2026 ».
  static String monthYear(DateTime date) {
    final local = date.toLocal();
    return '${_longMonths[local.month - 1]} ${local.year}';
  }

  /// Durée m:ss (vidéos, messages vocaux).
  static String duration(int milliseconds) {
    final total = (milliseconds / 1000).round().clamp(0, 1 << 31);
    return '${total ~/ 60}:${(total % 60).toString().padLeft(2, '0')}';
  }

  /// « 1 commentaire », « 3 commentaires ».
  static String plural(int count, String singular, [String? pluralForm]) =>
      '$count ${count > 1 ? (pluralForm ?? '${singular}s') : singular}';
}
