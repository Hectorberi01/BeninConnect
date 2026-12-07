/// Catégorie d'une notification (mêmes valeurs que l'API).
enum NotificationCategory {
  social('Social', 'Social'),
  communities('Communities', 'Communautés'),
  messages('Messages', 'Messages'),
  events('Events', 'Événements'),
  system('System', 'Système');

  const NotificationCategory(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static NotificationCategory fromApi(Object? value) =>
      values.firstWhere((c) => c.apiValue == value, orElse: () => system);
}
