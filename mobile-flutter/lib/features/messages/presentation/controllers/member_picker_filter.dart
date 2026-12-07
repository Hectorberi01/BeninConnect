import 'package:beninconnect/core/utils/text_search.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';

/// Membres à qui écrire : ni moi, ni les comptes officiels, ni les membres bloqués.
abstract final class MemberPickerFilter {
  static String subtitleOf(User u) => [u.profession, u.city].where((s) => s.isNotEmpty).join(' · ');

  static List<User> apply(
    Iterable<User> candidates, {
    required String query,
    required String me,
    Set<String> hidden = const {},
  }) {
    final q = query.trim();
    final seen = <String>{};
    return [
      for (final u in candidates)
        if (u.id != me &&
            !u.isOfficial &&
            !hidden.contains(u.id) &&
            seen.add(u.id) &&
            (q.isEmpty || TextSearch.matches(u.displayName, q) || TextSearch.matches(subtitleOf(u), q)))
          u,
    ];
  }
}
