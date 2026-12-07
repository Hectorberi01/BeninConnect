import 'package:beninconnect/features/voyages/domain/entities/trip_card.dart';

/// Page de trajets ; nextCursor null : dernière page.
class TripPage {
  const TripPage({required this.items, required this.total, this.nextCursor});

  final List<TripCard> items;
  final int total;
  final String? nextCursor;
}
