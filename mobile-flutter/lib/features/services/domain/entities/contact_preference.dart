/// Moyen de contact préféré.
enum ContactPreference {
  inApp('InApp', 'Messagerie'),
  phone('Phone', 'Téléphone'),
  whatsApp('WhatsApp', 'WhatsApp');

  const ContactPreference(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static ContactPreference fromApi(Object? value) => values.firstWhere((v) => v.apiValue == value, orElse: () => inApp);
}
