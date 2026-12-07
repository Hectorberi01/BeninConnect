import 'package:beninconnect/features/voyages/domain/entities/trip_currency.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_place.dart';
import 'package:beninconnect/features/voyages/domain/rules/booking_rules.dart';
import 'package:beninconnect/features/voyages/domain/rules/delivery_code_rules.dart';
import 'package:beninconnect/features/voyages/domain/rules/trip_day.dart';
import 'package:beninconnect/features/voyages/domain/rules/trip_form_rules.dart';
import 'package:beninconnect/features/voyages/domain/rules/trip_place_rules.dart';
import 'package:beninconnect/features/voyages/domain/rules/voyage_texts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TripDay', () {
    test('lecture, écriture et affichage', () {
      final day = TripDay.parse('2026-12-12')!;
      expect(day, DateTime(2026, 12, 12));
      expect(TripDay.toApi(day), '2026-12-12');
      expect(TripDay.format(day), 'sam. 12 déc.');
      expect(TripDay.format(day, withYear: true), 'sam. 12 déc. 2026');
      expect(TripDay.short(DateTime(2026, 3, 5)), '05/03/2026');
      expect(TripDay.parse(null), isNull);
      expect(TripDay.parse('abc'), isNull);
    });
  });

  group('VoyageTexts', () {
    test('kilos et prix', () {
      expect(VoyageTexts.kg(3), '3 kg');
      expect(VoyageTexts.kg(2.54), '2,5 kg');
      expect(VoyageTexts.price(null, TripCurrency.eur), 'Prix à convenir');
      expect(VoyageTexts.price(0, TripCurrency.eur), 'Gratuit');
      expect(VoyageTexts.price(10, TripCurrency.eur), '10 €/kg');
      expect(VoyageTexts.price(5000, TripCurrency.xof), '5 000 FCFA/kg');
    });

    test('lieux et pluriels', () {
      expect(VoyageTexts.place(const TripPlace(country: 'BJ', city: 'Cotonou')), 'Cotonou (Bénin)');
      expect(VoyageTexts.place(const TripPlace(country: 'FR')), 'France : toutes les villes');
      expect(VoyageTexts.plural(1, 'avis', 'avis'), '1 avis');
      expect(VoyageTexts.plural(3, 'envoi reçu', 'envois reçus'), '3 envois reçus');
    });
  });

  test('lieu de recherche : pays reconnu ou ville de 2 lettres', () {
    expect(TripPlaceRules.of('', ''), isNull);
    expect(TripPlaceRules.of('C', 'Atlantide'), isNull);
    final place = TripPlaceRules.of('Cotonou', 'Bénin')!;
    expect(place.country, 'BJ');
    expect(place.city, 'Cotonou');
    expect(TripPlaceRules.of('', 'France')!.city, isNull);
    expect(TripPlaceRules.of('Lyon', '')!.country, '');
  });

  group('TripFormRules', () {
    final now = DateTime(2026, 12, 4, 10);

    test('date, kilos, prix', () {
      expect(TripFormRules.dateError(DateTime(2026, 12, 4), maxDays: 90, now: now), isNull);
      expect(TripFormRules.dateError(DateTime(2026, 12, 3), maxDays: 90, now: now), isNotNull);
      expect(TripFormRules.dateError(DateTime(2027, 6, 1), maxDays: 90, now: now), isNotNull);
      expect(TripFormRules.capacityError(0.2, maxKg: 100), isNotNull);
      expect(TripFormRules.capacityError(8, maxKg: 100), isNull);
      expect(TripFormRules.priceError(''), isNull);
      expect(TripFormRules.priceError('10,5'), isNull);
      expect(TripFormRules.priceError('-2'), isNotNull);
    });

    test('même ville refusée', () {
      expect(
        TripFormRules.sameCity(fromCity: 'Porto-Novo', toCity: 'porto novo', fromCountry: 'BJ', toCountry: 'BJ'),
        isTrue,
      );
      expect(TripFormRules.sameCity(fromCity: 'Paris', toCity: 'Paris', fromCountry: 'FR', toCountry: 'BJ'), isFalse);
    });
  });

  test('réservation : poids et contenu', () {
    expect(BookingRules.maxWeight(3, 50), 3);
    expect(BookingRules.maxWeight(80, 50), 50);
    expect(BookingRules.weightError(0.2, min: 0.5, max: 3), 'Entre 0,5 et 3 kg.');
    expect(BookingRules.weightError(2, min: 0.5, max: 3), isNull);
    expect(BookingRules.descriptionValid('vêtements'), isFalse);
    expect(BookingRules.descriptionValid('vêtements pour enfants'), isTrue);
  });

  test('code de remise à 6 chiffres', () {
    expect(DeliveryCodeRules.valid('123456'), isTrue);
    expect(DeliveryCodeRules.valid('12345'), isFalse);
    expect(DeliveryCodeRules.valid('12a456'), isFalse);
  });
}
