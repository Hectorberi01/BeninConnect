import 'package:beninconnect/features/events/data/models/community_event_model.dart';
import 'package:beninconnect/features/events/domain/entities/event_filter.dart';
import 'package:beninconnect/features/events/domain/entities/event_period.dart';
import 'package:beninconnect/features/events/domain/entities/new_event.dart';
import 'package:beninconnect/features/events/domain/rules/event_form_rules.dart';
import 'package:beninconnect/features/events/domain/rules/event_texts.dart';
import 'package:beninconnect/features/events/presentation/controllers/event_updates_controller.dart';
import 'package:beninconnect/features/events/presentation/pages/events/logic/events_list_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'event_fixture.dart';

void main() {
  final now = DateTime(2026, 12, 3, 12);

  Map<EventFormField, String> validate({
    String title = 'Afterwork de la diaspora',
    String description = 'Une soirée pour se rencontrer entre membres.',
    String? category = 'Networking',
    DateTime? startsAt,
    String duration = '2',
    String capacity = '',
  }) =>
      EventFormRules.validate(
        title: title,
        description: description,
        category: category,
        city: 'Lyon',
        address: '12 rue de la République',
        startsAt: startsAt ?? DateTime(2026, 12, 10, 18),
        duration: duration,
        capacity: capacity,
        now: now,
      );

  group('EventFormRules', () {
    test('formulaire complet : aucune erreur (capacité facultative)', () {
      expect(validate(), isEmpty);
      expect(validate(capacity: '30'), isEmpty);
    });

    test('date passée, durée et capacité hors limites', () {
      expect(validate(startsAt: DateTime(2026, 12, 1)).keys, [EventFormField.date]);
      expect(validate(duration: '0').keys, [EventFormField.duration]);
      expect(validate(duration: '73').keys, [EventFormField.duration]);
      expect(validate(capacity: '1').keys, [EventFormField.capacity]);
      expect(validate(capacity: 'beaucoup').keys, [EventFormField.capacity]);
    });

    test('titre, description et catégorie', () {
      final errors = validate(title: 'Fête', description: 'Trop court', category: null);
      expect(errors.keys, containsAll([EventFormField.title, EventFormField.description, EventFormField.category]));
    });
  });

  group('EventTexts', () {
    test('participants avec ou sans capacité', () {
      expect(EventTexts.participants(eventFixture(participantIds: ['a', 'b'], capacity: 30)), '2 / 30 participants');
      expect(EventTexts.participants(eventFixture(participantIds: ['a'])), '1 participant');
    });

    test('horaire sur un jour ou plusieurs', () {
      expect(EventTexts.schedule(eventFixture()), 'Mardi 1 décembre 2026 · 18:00 – 20:00');
      expect(
        EventTexts.schedule(eventFixture(endsAt: DateTime(2026, 12, 3, 12))),
        'Du 1 décembre au 3 décembre · 18:00',
      );
    });
  });

  test('complet et inscription', () {
    final full = eventFixture(capacity: 2, participantIds: ['a', 'b']);
    expect(full.isFull, isTrue);
    expect(full.isParticipating('a'), isTrue);
    expect(eventFixture().isFull, isFalse);
  });

  test('JSON de l’API et création', () {
    final e = CommunityEventModel.fromJson(const {
      'id': 'e1',
      'title': 'Concert',
      'description': 'Musique',
      'category': 'Culture',
      'city': 'Cotonou',
      'country': 'Bénin',
      'address': 'Place',
      'startsAt': '2026-12-20T18:00:00Z',
      'endsAt': '2026-12-20T22:00:00Z',
      'organizerId': 'u1',
      'communityId': null,
      'imagePath': 'Events/event_01.jpg',
      'capacity': 100,
      'participantIds': ['u2'],
    });
    expect(e.capacity, 100);
    expect(e.participantCount, 1);
    final json = CommunityEventModel.toJson(
      NewEvent(
        title: ' Concert ',
        description: 'Musique live',
        category: 'Culture',
        city: 'Cotonou',
        country: 'Bénin',
        address: 'Place',
        startsAt: DateTime.utc(2026, 12, 20, 18),
        endsAt: DateTime.utc(2026, 12, 20, 20),
      ),
    );
    expect(json['title'], 'Concert');
    expect(json['startsAt'], '2026-12-20T18:00:00.000Z');
    expect(json['capacity'], isNull);
  });

  test('liste : version à jour et libellé du compte', () {
    final updated = eventFixture(participantIds: ['me']);
    final list = EventUpdatesController.apply([eventFixture(), eventFixture(id: 'e2')], {'e1': updated});
    expect(list.first.participantIds, ['me']);
    expect(const EventsListState().countLabel, 'Aucun événement');
    expect(EventsListState(items: [eventFixture(), eventFixture(id: 'e2')]).countLabel, '2 événements à venir');
    expect(const EventFilter().isEmpty, isTrue);
    expect(const EventFilter(period: EventPeriod.thisWeek).isEmpty, isFalse);
  });
}
