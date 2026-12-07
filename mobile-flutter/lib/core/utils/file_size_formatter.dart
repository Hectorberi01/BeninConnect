/// Taille lisible : « 850 o », « 120 Ko », « 2,4 Mo ».
abstract final class FileSizeFormatter {
  static String format(int bytes) {
    if (bytes < 1024) return '$bytes o';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} Ko';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1).replaceAll('.', ',')} Mo';
  }
}
