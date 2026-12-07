/// Période du filtre (mêmes valeurs que l'API).
enum EventPeriod {
  all('All', 'Toutes les dates'),
  thisWeek('ThisWeek', 'Cette semaine'),
  thisMonth('ThisMonth', 'Ce mois-ci'),
  later('Later', 'Plus tard');

  const EventPeriod(this.apiValue, this.label);

  final String apiValue;
  final String label;
}
