import 'package:beninconnect/features/places/domain/rules/place_text.dart';
import 'package:beninconnect/features/places/domain/rules/places.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('normalisation souple', () {
    expect(PlaceText.normalize(' Porto-Novo '), 'porto novo');
    expect(PlaceText.normalize("Côte d'Ivoire"), 'cote d ivoire');
    expect(PlaceText.capitalizeFirst('  lyon'), '  Lyon');
  });

  test('code pays : nom, variante ou code', () {
    expect(Places.countryCode('benin'), 'BJ');
    expect(Places.countryCode('fr'), 'FR');
    expect(Places.countryCode('Angleterre'), 'GB');
    expect(Places.countryCode('Atlantide'), isNull);
    expect(Places.countryError('Atlantide'), isNotNull);
    expect(Places.countryError(''), isNull);
  });

  test('ville connue, sinon ville principale du pays', () {
    expect(Places.matchCity('abomey calavi')?.name, 'Abomey-Calavi');
    expect(Places.matchCity('Paris', country: 'BJ'), isNull);
    final known = Places.coordinates('Lyon', 'FR')!;
    expect(known.lat, closeTo(45.76, 0.01));
    final fallback = Places.coordinates('Petit village', 'BJ')!;
    expect(fallback.lat, closeTo(6.37, 0.01));
    expect(Places.coordinates('Lyon', null), isNull);
  });

  test('suggestions sans la ville déjà saisie', () {
    final names = Places.suggestCities('par').map((c) => c.name);
    expect(names, contains('Parakou'));
    expect(Places.suggestCities('Paris'), isEmpty);
    expect(Places.suggestCities('co', country: 'BJ').map((c) => c.country).toSet(), {'BJ'});
    expect(Places.suggestCountries('bé'), contains('Bénin'));
  });
}
