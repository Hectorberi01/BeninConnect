import 'package:beninconnect/core/utils/text_search.dart';
import 'package:beninconnect/features/communities/domain/entities/community.dart';

/// Règles de la recherche globale.
abstract final class SearchRules {
  static const minLength = 2;

  static const suggestions = ['Paris', 'Montréal', 'Étudiants', 'Emploi', 'Cuisine', 'Tech', 'Concert'];

  static bool ready(String query) => query.trim().length >= minLength;

  /// « #cotonou » → « cotonou » (publications portant ce hashtag) ; null sinon.
  static String? hashtag(String query) {
    final q = query.trim();
    return q.startsWith('#') && q.length > 1 ? q.substring(1) : null;
  }

  static bool communityMatches(Community c, String query) =>
      TextSearch.matches(c.name, query) || TextSearch.matches(c.description, query) || TextSearch.matches(c.category, query);

  /// « 1 résultat », « 3 résultats ».
  static String count(int total) => total == 1 ? '1 résultat' : '$total résultats';
}
