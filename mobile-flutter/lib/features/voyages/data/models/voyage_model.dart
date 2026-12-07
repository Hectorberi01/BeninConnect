import 'package:beninconnect/features/voyages/domain/rules/trip_day.dart';
import 'package:beninconnect/features/voyages/domain/entities/booking.dart';
import 'package:beninconnect/features/voyages/domain/entities/booking_input.dart';
import 'package:beninconnect/features/voyages/domain/entities/booking_status.dart';
import 'package:beninconnect/features/voyages/domain/entities/delivery_code.dart';
import 'package:beninconnect/features/voyages/domain/entities/my_trip.dart';
import 'package:beninconnect/features/voyages/domain/entities/parcel_category.dart';
import 'package:beninconnect/features/voyages/domain/entities/route_alert.dart';
import 'package:beninconnect/features/voyages/domain/entities/route_alert_input.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_card.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_currency.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_detail.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_hidden_reason.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_input.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_page.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_status.dart';
import 'package:beninconnect/features/voyages/domain/entities/voyage_person.dart';
import 'package:beninconnect/features/voyages/domain/entities/voyage_review.dart';
import 'package:beninconnect/features/voyages/domain/entities/voyage_review_page.dart';
import 'package:beninconnect/features/voyages/domain/entities/voyage_stats.dart';
import 'package:beninconnect/features/voyages/domain/entities/voyages_info.dart';

/// Objet JSON de l'API.
typedef VoyageJson = Map<String, Object?>;

/// Conversion JSON des voyages.
abstract final class VoyageModel {
  static String _s(VoyageJson j, String k) => j[k] as String? ?? '';
  static String? _os(VoyageJson j, String k) {
    final v = j[k] as String?;
    return v == null || v.isEmpty ? null : v;
  }

  static double _d(VoyageJson j, String k) => (j[k] as num?)?.toDouble() ?? 0;
  static int _i(VoyageJson j, String k) => (j[k] as num?)?.toInt() ?? 0;
  static bool _b(VoyageJson j, String k) => j[k] as bool? ?? false;
  static DateTime _date(VoyageJson j, String k) => DateTime.tryParse(j[k] as String? ?? '')?.toLocal() ?? DateTime.now();
  static DateTime _day(VoyageJson j, String k) => TripDay.parse(j[k]) ?? TripDay.today();
  static List<VoyageJson> _list(Object? v) => (v as List<Object?>? ?? const []).cast<VoyageJson>();
  static VoyageJson _obj(Object? v) => v as VoyageJson? ?? const {};

  static VoyagePerson person(VoyageJson j) => VoyagePerson(
        id: _s(j, 'id'),
        name: _s(j, 'name'),
        avatarColor: _s(j, 'avatarColor'),
        avatarImage: _os(j, 'avatarImage'),
      );

  static TripCard card(VoyageJson j) => TripCard(
        id: _s(j, 'id'),
        traveler: person(_obj(j['traveler'])),
        fromCountry: _s(j, 'fromCountry'),
        fromCity: _s(j, 'fromCity'),
        toCountry: _s(j, 'toCountry'),
        toCity: _s(j, 'toCity'),
        departureDate: _day(j, 'departureDate'),
        capacityKg: _d(j, 'capacityKg'),
        remainingKg: _d(j, 'remainingKg'),
        pricePerKg: (j['pricePerKg'] as num?)?.toDouble(),
        currency: TripCurrency.fromApi(j['currency']),
        acceptedCategories: [for (final c in (j['acceptedCategories'] as List<Object?>? ?? const [])) ParcelCategory.fromApi(c)],
        status: TripStatus.fromApi(j['status']),
        travelerRating: _d(j, 'travelerRating'),
        travelerReviewCount: _i(j, 'travelerReviewCount'),
        trustedTraveler: _b(j, 'trustedTraveler'),
        isMine: _b(j, 'isMine'),
      );

  static List<TripCard> cards(Object? json) => _list(json).map(card).toList();

  static TripPage page(VoyageJson j) => TripPage(items: cards(j['items']), total: _i(j, 'total'), nextCursor: _os(j, 'nextCursor'));

  static Booking booking(VoyageJson j) => Booking(
        id: _s(j, 'id'),
        tripId: _s(j, 'tripId'),
        fromCity: _s(j, 'fromCity'),
        toCity: _s(j, 'toCity'),
        departureDate: _day(j, 'departureDate'),
        tripStatus: TripStatus.fromApi(j['tripStatus']),
        sender: person(_obj(j['sender'])),
        traveler: person(_obj(j['traveler'])),
        iAmTraveler: _b(j, 'iAmTraveler'),
        weightKg: _d(j, 'weightKg'),
        category: ParcelCategory.fromApi(j['category']),
        description: _s(j, 'description'),
        status: BookingStatus.fromApi(j['status']),
        declineReason: _os(j, 'declineReason'),
        conversationId: _os(j, 'conversationId'),
        hasCode: _b(j, 'hasCode'),
        codeLocked: _b(j, 'codeLocked'),
        createdAt: _date(j, 'createdAt'),
        disputeReason: _os(j, 'disputeReason'),
        resolutionNote: _os(j, 'resolutionNote'),
        canReview: _b(j, 'canReview'),
      );

  static List<Booking> bookings(Object? json) => _list(json).map(booking).toList();

  static TripDetail detail(VoyageJson j) => TripDetail(
        trip: card(_obj(j['trip'])),
        dropOffZones: _os(j, 'dropOffZones'),
        notes: _os(j, 'notes'),
        travelerDeliveries: _i(j, 'travelerDeliveries'),
        myBooking: j['myBooking'] == null ? null : booking(_obj(j['myBooking'])),
        canBook: _b(j, 'canBook'),
        hiddenReason: TripHiddenReason.fromApi(j['hiddenReason']),
        createdAt: _date(j, 'createdAt'),
      );

  static List<MyTrip> myTrips(Object? json) => [
        for (final j in _list(json))
          MyTrip(detail: detail(_obj(j['detail'])), bookings: bookings(j['bookings']), pendingCount: _i(j, 'pendingCount')),
      ];

  static DeliveryCode code(VoyageJson j) => DeliveryCode(code: _s(j, 'code'), shareText: _s(j, 'shareText'));

  static VoyageReviewPage reviews(VoyageJson j) => VoyageReviewPage(
        items: [
          for (final r in _list(j['items']))
            VoyageReview(
              id: _s(r, 'id'),
              author: person(_obj(r['author'])),
              rating: _i(r, 'rating'),
              comment: _os(r, 'comment'),
              createdAt: _date(r, 'createdAt'),
              aboutTraveler: _b(r, 'aboutTraveler'),
            ),
        ],
        ratingAverage: _d(j, 'ratingAverage'),
        ratingCount: _i(j, 'ratingCount'),
      );

  static VoyageStats stats(VoyageJson j) => VoyageStats(
        deliveriesAsTraveler: _i(j, 'deliveriesAsTraveler'),
        shipmentsDelivered: _i(j, 'shipmentsDelivered'),
        ratingAverage: _d(j, 'ratingAverage'),
        ratingCount: _i(j, 'ratingCount'),
        trustedTraveler: _b(j, 'trustedTraveler'),
        upcomingTrips: cards(j['upcomingTrips']),
      );

  static RouteAlert alert(VoyageJson j) => RouteAlert(
        id: _s(j, 'id'),
        fromCountry: _s(j, 'fromCountry'),
        fromCity: _os(j, 'fromCity'),
        toCountry: _s(j, 'toCountry'),
        toCity: _os(j, 'toCity'),
        before: TripDay.parse(j['before']),
      );

  static List<RouteAlert> alerts(Object? json) => _list(json).map(alert).toList();

  static VoyagesInfo info(VoyageJson j) => VoyagesInfo(
        intermediation: _s(j, 'intermediation'),
        travelerResponsibility: _s(j, 'travelerResponsibility'),
        prohibitedItems: (j['prohibitedItems'] as List<Object?>? ?? const []).cast<String>(),
        travelerAdvice: (j['travelerAdvice'] as List<Object?>? ?? const []).cast<String>(),
        customsLinks: [for (final l in _list(j['customsLinks'])) (label: _s(l, 'label'), url: _s(l, 'url'))],
        maxDaysAhead: (j['maxDaysAhead'] as num?)?.toInt() ?? 90,
        minBookingKg: (j['minBookingKg'] as num?)?.toDouble() ?? 0.5,
        maxBookingKg: (j['maxBookingKg'] as num?)?.toDouble() ?? 50,
        maxCapacityKg: (j['maxCapacityKg'] as num?)?.toDouble() ?? 100,
        maxAlerts: (j['maxAlerts'] as num?)?.toInt() ?? 5,
      );

  static VoyageJson tripToJson(TripInput t) => {
        'fromCountry': t.fromCountry,
        'fromCity': t.fromCity,
        'toCountry': t.toCountry,
        'toCity': t.toCity,
        'departureDate': TripDay.toApi(t.departureDate),
        'capacityKg': t.capacityKg,
        'pricePerKg': t.pricePerKg,
        'currency': t.currency.apiValue,
        'acceptedCategories': [for (final c in t.acceptedCategories) c.apiValue],
        'dropOffZones': t.dropOffZones,
        'notes': t.notes,
      };

  static VoyageJson bookingToJson(BookingInput b) =>
      {'weightKg': b.weightKg, 'category': b.category.apiValue, 'description': b.description, 'certified': b.certified};

  static VoyageJson alertToJson(RouteAlertInput a) => {
        'fromCountry': a.from.country,
        'fromCity': a.from.city,
        'toCountry': a.to.country,
        'toCity': a.to.city,
        'after': null,
        'before': a.before == null ? null : TripDay.toApi(a.before!),
      };
}
