/// État de la version installée selon le serveur.
enum AppUpdateStatus {
  upToDate('UP_TO_DATE'),
  updateAvailable('UPDATE_AVAILABLE'),
  updateRequired('UPDATE_REQUIRED'),
  unknown('UNKNOWN');

  const AppUpdateStatus(this.apiValue);

  final String apiValue;

  static AppUpdateStatus fromApi(Object? value) => values.firstWhere((v) => v.apiValue == value, orElse: () => unknown);
}
