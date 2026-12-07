/// Demande de réservation de kilos.
abstract final class BookingRules {
  static const minDescription = 10;
  static const maxDescription = 500;

  /// Au plus les kilos restants et la limite du serveur.
  static double maxWeight(double remainingKg, double maxBookingKg) => remainingKg < maxBookingKg ? remainingKg : maxBookingKg;

  static String? weightError(double? kg, {required double min, required double max}) {
    if (kg == null) return null;
    return kg >= min && kg <= max ? null : 'Entre ${_kg(min)} et ${_kg(max)} kg.';
  }

  static bool descriptionValid(String text) => text.trim().length >= minDescription;

  static String _kg(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString().replaceAll('.', ',');
}
