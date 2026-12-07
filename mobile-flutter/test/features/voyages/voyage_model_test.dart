import 'package:beninconnect/features/voyages/data/models/voyage_model.dart';
import 'package:beninconnect/features/voyages/domain/entities/booking_status.dart';
import 'package:beninconnect/features/voyages/domain/entities/parcel_category.dart';
import 'package:beninconnect/features/voyages/domain/entities/route_alert_input.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_currency.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_input.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_place.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_status.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _person(String id) => {'id': id, 'name': 'Awa D.', 'avatarColor': '#087F5B'};

Map<String, Object?> _booking(String status) => {
      'id': 'b1',
      'tripId': 't1',
      'departureDate': '2026-12-20',
      'sender': _person('s'),
      'traveler': _person('v'),
      'iAmTraveler': true,
      'weightKg': 3.5,
      'category': 'Clothes',
      'status': status,
      'createdAt': '2026-12-01T10:00:00Z',
    };

void main() {
  test('détail de trajet avec ma réservation', () {
    final detail = VoyageModel.detail({
      'trip': {
        'id': 't1',
        'traveler': _person('v'),
        'fromCity': 'Paris',
        'toCity': 'Cotonou',
        'departureDate': '2026-12-20',
        'capacityKg': 10,
        'remainingKg': 6.5,
        'pricePerKg': null,
        'currency': 'XOF',
        'acceptedCategories': ['Documents', 'DryFood'],
        'status': 'Full',
      },
      'myBooking': _booking('Accepted'),
      'canBook': false,
      'hiddenReason': 'None',
      'createdAt': '2026-12-01T10:00:00Z',
    });
    final t = detail.trip;
    expect(t.departureDate, DateTime(2026, 12, 20));
    expect(t.remainingKg, 6.5);
    expect(t.pricePerKg, isNull);
    expect(t.currency, TripCurrency.xof);
    expect(t.acceptedCategories, [ParcelCategory.documents, ParcelCategory.dryFood]);
    expect(t.status, TripStatus.full);
    expect(t.isActive, isTrue);
    expect(detail.myBooking!.status, BookingStatus.accepted);
  });

  test('mon trajet : modifiable tant que rien n’est accepté', () {
    final trips = VoyageModel.myTrips([
      {
        'detail': {
          'trip': {'id': 't1', 'traveler': _person('v'), 'departureDate': '2026-12-20', 'status': 'Open'},
          'hiddenReason': 'None',
        },
        'bookings': [_booking('Pending')],
        'pendingCount': 1,
      },
      {
        'detail': {
          'trip': {'id': 't2', 'traveler': _person('v'), 'departureDate': '2026-12-21', 'status': 'Open'},
          'hiddenReason': 'Reports',
        },
        'bookings': [_booking('Accepted')],
        'pendingCount': 0,
      },
    ]);
    expect(trips[0].editable, isTrue);
    expect(trips[0].bookings.single.other.id, 's');
    expect(trips[1].editable, isFalse);
    expect(trips[1].hidden, isTrue);
  });

  test('envois JSON : dates seules et lieux', () {
    final trip = VoyageModel.tripToJson(
      TripInput(
        fromCountry: 'FR',
        fromCity: 'Paris',
        toCountry: 'BJ',
        toCity: 'Cotonou',
        departureDate: DateTime(2026, 12, 20),
        capacityKg: 8,
        currency: TripCurrency.eur,
        acceptedCategories: const [ParcelCategory.clothes],
      ),
    );
    expect(trip['departureDate'], '2026-12-20');
    expect(trip['acceptedCategories'], ['Clothes']);
    expect(trip['pricePerKg'], isNull);

    final alert = VoyageModel.alertToJson(
      RouteAlertInput(
        from: const TripPlace(country: 'FR'),
        to: const TripPlace(country: 'BJ', city: 'Cotonou'),
        before: DateTime(2027, 1, 15),
      ),
    );
    expect(alert['fromCity'], isNull);
    expect(alert['toCity'], 'Cotonou');
    expect(alert['before'], '2027-01-15');
  });
}
