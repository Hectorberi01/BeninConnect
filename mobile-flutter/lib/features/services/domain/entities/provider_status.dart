/// Statut du profil prestataire.
enum ProviderStatus {
  draft('Draft'),
  pendingReview('PendingReview'),
  active('Active'),
  suspended('Suspended');

  const ProviderStatus(this.apiValue);

  final String apiValue;

  static ProviderStatus fromApi(Object? value) => values.firstWhere((v) => v.apiValue == value, orElse: () => draft);
}
