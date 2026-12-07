import 'package:beninconnect/features/posts/domain/entities/post_rules.dart';
import 'package:beninconnect/features/posts/domain/entities/post_visibility.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PostRules.validate', () {
    test('refuse un texte vide ou trop court', () {
      expect(PostRules.validate('   ', PostVisibility.public, null), isNotNull);
      expect(PostRules.validate('ab', PostVisibility.public, null), contains('au moins'));
    });

    test('refuse un texte trop long', () {
      final long = 'a' * (PostRules.maxLength + 1);
      expect(PostRules.validate(long, PostVisibility.public, null), contains('dépasser'));
    });

    test('exige une communauté pour une publication réservée aux membres', () {
      expect(PostRules.validate('Bonjour', PostVisibility.communityMembers, null), contains('communauté'));
      expect(PostRules.validate('Bonjour', PostVisibility.communityMembers, 'c1'), isNull);
    });

    test('accepte une publication publique valide', () {
      expect(PostRules.validate('Bonjour à tous', PostVisibility.public, null), isNull);
    });
  });
}
