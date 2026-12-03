import 'package:beninconnect/core/utils/text_search.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ignore la casse et les accents', () {
    expect(TextSearch.matches('Béninois de Lyon', 'BENINOIS'), isTrue);
    expect(TextSearch.matches('Cuisine béninoise', 'beninoise'), isTrue);
  });

  test('pas de correspondance', () {
    expect(TextSearch.matches('Paris', 'Lyon'), isFalse);
    expect(TextSearch.matches(null, 'Lyon'), isFalse);
  });
}
