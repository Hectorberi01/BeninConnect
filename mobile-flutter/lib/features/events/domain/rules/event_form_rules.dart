/// Champs validés de la création d'événement.
enum EventFormField { title, description, category, city, address, date, duration, capacity }

/// Règles de création (mêmes que l'app Expo et le serveur).
abstract final class EventFormRules {
  static const maxTitle = 80;
  static const maxDescription = 1000;

  /// Erreurs par champ ; valide si la map est vide.
  static Map<EventFormField, String> validate({
    required String title,
    required String description,
    required String? category,
    required String city,
    required String address,
    required DateTime? startsAt,
    required String duration,
    required String capacity,
    DateTime? now,
  }) {
    final hours = int.tryParse(duration.trim());
    final places = capacity.trim();
    final placesValue = int.tryParse(places);
    final errors = <EventFormField, String?>{
      EventFormField.title: _length(title, 'Le titre', 5, maxTitle),
      EventFormField.description: _length(description, 'La description', 20, maxDescription),
      EventFormField.category: category == null ? 'Choisissez une catégorie.' : null,
      EventFormField.city: city.trim().isEmpty ? 'La ville est obligatoire.' : null,
      EventFormField.address: address.trim().isEmpty ? "L'adresse est obligatoire." : null,
      EventFormField.date: startsAt == null
          ? 'Choisissez une date et une heure.'
          : !startsAt.isAfter(now ?? DateTime.now())
              ? "L'événement doit avoir lieu dans le futur."
              : null,
      EventFormField.duration: hours != null && hours >= 1 && hours <= 72 ? null : 'Durée entre 1 et 72 heures.',
      EventFormField.capacity: places.isEmpty || (placesValue != null && placesValue >= 2 && placesValue <= 10000)
          ? null
          : 'Capacité entre 2 et 10 000 (laisser vide pour illimité).',
    };
    return {
      for (final e in errors.entries)
        if (e.value != null) e.key: e.value!,
    };
  }

  static String? _length(String value, String label, int min, int max) {
    final n = value.trim().length;
    if (n == 0) return '$label est obligatoire.';
    if (n < min) return '$label doit contenir au moins $min caractères.';
    if (n > max) return '$label ne doit pas dépasser $max caractères.';
    return null;
  }
}
