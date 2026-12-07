/// Comparaison souple des noms de lieux.
abstract final class PlaceText {
  static const _accents = {
    'à': 'a', 'â': 'a', 'ä': 'a', 'á': 'a', 'ã': 'a', 'å': 'a', 'ç': 'c', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
    'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', 'ñ': 'n', 'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o',
    'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ý': 'y', 'ÿ': 'y', 'œ': 'oe', 'æ': 'ae',
  };

  /// Minuscules, sans accents, tirets ni apostrophes : « porto novo » = « Porto-Novo ».
  static String normalize(String text) {
    final lower = text.toLowerCase();
    final buffer = StringBuffer();
    for (final char in lower.split('')) {
      buffer.write(_accents[char] ?? (const {'-', "'", '’', '.'}.contains(char) ? ' ' : char));
    }
    return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Première lettre en majuscule, le reste tel que saisi.
  static String capitalizeFirst(String text) {
    final index = text.indexOf(RegExp(r'\S'));
    if (index < 0) return text;
    return text.substring(0, index) + text[index].toUpperCase() + text.substring(index + 1);
  }
}
