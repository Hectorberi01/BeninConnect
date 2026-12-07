import 'package:beninconnect/features/voyages/domain/entities/booking_status.dart';
import 'package:beninconnect/shared/widgets/app_tag.dart';
import 'package:flutter/material.dart';

/// État d'une réservation de kilos.
class BookingStatusTag extends StatelessWidget {
  const BookingStatusTag({super.key, required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) => AppTag(
        label: status.label,
        tone: switch (status) {
          BookingStatus.pending || BookingStatus.disputed => AppTagTone.warning,
          BookingStatus.accepted || BookingStatus.delivered => AppTagTone.primary,
          _ => AppTagTone.neutral,
        },
      );
}
