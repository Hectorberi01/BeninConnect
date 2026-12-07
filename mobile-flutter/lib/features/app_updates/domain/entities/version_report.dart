/// Dernier envoi de la version installée.
class VersionReport {
  const VersionReport({required this.at, required this.userId, required this.version});

  final DateTime at;
  final String? userId;
  final String version;
}
