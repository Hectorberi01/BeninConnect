import 'package:beninconnect/features/profile/domain/entities/profile_rules.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile_edit/logic/interests_selection.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ajoute puis retire un centre d’intérêt', () {
    final (added, error) = InterestsSelection.toggle(const ['Musique'], 'Danse');
    expect(added, ['Musique', 'Danse']);
    expect(error, isNull);
    final (removed, _) = InterestsSelection.toggle(added, 'Musique');
    expect(removed, ['Danse']);
  });

  test('refuse un septième centre d’intérêt', () {
    final full = ProfileRules.interests.take(ProfileRules.maxInterests).toList();
    final (result, error) = InterestsSelection.toggle(full, ProfileRules.interests.last);
    expect(result, full);
    expect(error, contains('Maximum'));
  });
}
