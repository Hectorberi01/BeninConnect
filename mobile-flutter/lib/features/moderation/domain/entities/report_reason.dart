/// Motif d'un signalement.
enum ReportReason {
  inappropriate('Inappropriate', 'Contenu inapproprié ou choquant'),
  harassment('Harassment', 'Harcèlement ou propos haineux'),
  spam('Spam', 'Spam ou arnaque'),
  falseInformation('FalseInformation', 'Fausse information'),
  other('Other', 'Autre raison');

  const ReportReason(this.apiValue, this.label);

  final String apiValue;
  final String label;
}
