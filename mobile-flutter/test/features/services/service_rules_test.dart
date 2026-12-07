import 'package:beninconnect/features/places/domain/rules/places.dart';
import 'package:beninconnect/features/services/domain/entities/contact_preference.dart';
import 'package:beninconnect/features/services/domain/entities/price_type.dart';
import 'package:beninconnect/features/services/domain/entities/service_search_filter.dart';
import 'package:beninconnect/features/services/domain/entities/service_sort.dart';
import 'package:beninconnect/features/services/domain/rules/offering_form_rules.dart';
import 'package:beninconnect/features/services/domain/rules/provider_form_rules.dart';
import 'package:beninconnect/features/services/domain/rules/quote_rules.dart';
import 'package:beninconnect/features/services/domain/rules/service_price.dart';
import 'package:beninconnect/features/services/domain/rules/service_texts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ServicePrice', () {
    test('euros et francs CFA', () {
      expect(ServicePrice.of(PriceType.from, 60, 'EUR'), 'à partir de 60 €');
      expect(ServicePrice.of(PriceType.hourly, 15.5, 'EUR'), '15,50 € / h');
      expect(ServicePrice.of(PriceType.fixed, 5000, 'XOF'), '5 000 F CFA');
      expect(ServicePrice.of(PriceType.quote, 10, 'EUR'), 'Sur devis');
      expect(ServicePrice.of(PriceType.from, null, 'EUR'), 'Sur devis');
    });

    test('saisie avec virgule', () {
      expect(ServicePrice.parse('12,5'), 12.5);
      expect(ServicePrice.parse('abc'), isNull);
    });
  });

  group('ServiceTexts', () {
    test('durée, initiales, délai de réponse', () {
      expect(ServiceTexts.duration(45), '45 min');
      expect(ServiceTexts.duration(90), '1 h 30');
      expect(ServiceTexts.duration(120), '2 h');
      expect(ServiceTexts.initials('awa  dossou kpodo'), 'AD');
      expect(ServiceTexts.responseTime(null), isNull);
      expect(ServiceTexts.responseTime(30), 'Répond en moins d’une heure');
      expect(ServiceTexts.responseTime(180), 'Répond en 3 h environ');
      expect(ServiceTexts.providerCount(2), '2 prestataires');
    });
  });

  group('Formulaires', () {
    test('profil : zone et contact', () {
      expect(ProviderFormRules.zoneValid(hasCoordinates: true, atHome: false, premises: false), isFalse);
      expect(ProviderFormRules.zoneValid(hasCoordinates: true, atHome: false, premises: true), isTrue);
      expect(ProviderFormRules.contactValid(ContactPreference.inApp, ''), isTrue);
      expect(ProviderFormRules.contactValid(ContactPreference.phone, '06 12'), isFalse);
      expect(ProviderFormRules.contactValid(ContactPreference.whatsApp, '+229 97 00 00 00'), isTrue);
      expect(ProviderFormRules.cleanPhone('+33 6‎12'), '+33 612');
    });

    test('offre : catégorie, titre et prix', () {
      bool valid(PriceType type, double? amount) =>
          OfferingFormRules.isValid(categoryId: 'c', title: 'Tresses', priceType: type, amount: amount);
      expect(valid(PriceType.quote, null), isTrue);
      expect(valid(PriceType.fixed, 0), isFalse);
      expect(valid(PriceType.fixed, 20), isTrue);
      expect(OfferingFormRules.isValid(categoryId: null, title: 'Tresses', priceType: PriceType.quote, amount: null), isFalse);
    });

    test('devis : message et date', () {
      expect(QuoteRules.messageValid('court'), isFalse);
      expect(QuoteRules.messageValid('Besoin de tresses samedi'), isTrue);
      final now = DateTime(2026, 12, 4, 15);
      expect(QuoteRules.dateValid(DateTime(2026, 12, 4), now: now), isTrue);
      expect(QuoteRules.dateValid(DateTime(2026, 12, 3), now: now), isFalse);
      expect(QuoteRules.dateValid(null, now: now), isTrue);
    });
  });

  test('tri par distance seulement avec une ville', () {
    const filter = ServiceSearchFilter(sort: ServiceSort.distance);
    expect(filter.effectiveSort, ServiceSort.relevance);
    expect(filter.copyWith(city: () => Places.matchCity('Cotonou')).effectiveSort, ServiceSort.distance);
  });
}
