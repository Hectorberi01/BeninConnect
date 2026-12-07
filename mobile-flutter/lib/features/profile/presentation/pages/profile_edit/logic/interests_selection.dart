import 'package:beninconnect/features/profile/domain/entities/profile_rules.dart';

/// Ajout ou retrait d'un centre d'intérêt (6 au plus).
abstract final class InterestsSelection {
  /// Nouvelle sélection et message si la limite est atteinte.
  static (List<String>, String?) toggle(List<String> current, String interest) {
    if (current.contains(interest)) return ([...current]..remove(interest), null);
    if (current.length >= ProfileRules.maxInterests) {
      return (current, "Maximum ${ProfileRules.maxInterests} centres d'intérêt.");
    }
    return ([...current, interest], null);
  }
}
