import 'package:flutter/painting.dart';

/// Couleur « #RRGGBB » de l'API (couleur d'avatar).
abstract final class ColorParser {
  static Color fromHex(String? hex, {Color fallback = const Color(0xFF087F5B)}) {
    final value = hex?.replaceFirst('#', '') ?? '';
    if (value.length != 6) return fallback;
    final parsed = int.tryParse(value, radix: 16);
    return parsed == null ? fallback : Color(0xFF000000 | parsed);
  }
}
