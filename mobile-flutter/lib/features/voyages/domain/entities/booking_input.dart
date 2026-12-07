import 'package:beninconnect/features/voyages/domain/entities/parcel_category.dart';

/// Demande de réservation (attestation obligatoire).
class BookingInput {
  const BookingInput({required this.weightKg, required this.category, required this.description, required this.certified});

  final double weightKg;
  final ParcelCategory category;
  final String description;
  final bool certified;
}
