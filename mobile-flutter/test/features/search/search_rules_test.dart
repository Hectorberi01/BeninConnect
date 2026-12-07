import 'package:beninconnect/features/search/domain/entities/search_scope.dart';
import 'package:beninconnect/features/search/domain/rules/search_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('recherche prête dès 2 caractères', () {
    expect(SearchRules.ready(' a '), isFalse);
    expect(SearchRules.ready('ab'), isTrue);
  });

  test('hashtag', () {
    expect(SearchRules.hashtag('#Cotonou'), 'Cotonou');
    expect(SearchRules.hashtag('#'), isNull);
    expect(SearchRules.hashtag('Cotonou'), isNull);
  });

  test('portées', () {
    expect(SearchScope.all.includes(SearchScope.events), isTrue);
    expect(SearchScope.people.includes(SearchScope.people), isTrue);
    expect(SearchScope.people.includes(SearchScope.posts), isFalse);
  });

  test('nombre de résultats', () {
    expect(SearchRules.count(1), '1 résultat');
    expect(SearchRules.count(0), '0 résultats');
  });
}
