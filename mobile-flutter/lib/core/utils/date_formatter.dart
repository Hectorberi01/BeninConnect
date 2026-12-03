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

  /// « 1 commentaire », « 3 commentaires ».
  static String plural(int count, String singular, [String? pluralForm]) =>
      '$count ${count > 1 ? (pluralForm ?? '${singular}s') : singular}';
}
