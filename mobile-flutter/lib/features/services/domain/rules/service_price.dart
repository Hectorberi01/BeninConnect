import 'package:beninconnect/features/services/domain/entities/price_type.dart';

/// Prix affichés : « à partir de 60 € », « 15 € / h », « 5 000 F CFA », « Sur devis ».
abstract final class ServicePrice {
  static String of(PriceType type, double? amount, String currency) {
    if (type == PriceType.quote || amount == null) return 'Sur devis';
    final text = money(amount, currency);
    return switch (type) {
      PriceType.from => 'à partir de $text',
      PriceType.hourly => '$text / h',
      _ => text,
    };
  }

  /// Montant en euros (2 décimales si besoin) ou en francs CFA (sans décimale).
  static String money(double amount, String currency) {
    final cfa = currency == 'XOF';
    final rounded = cfa ? amount.roundToDouble() : (amount * 100).round() / 100;
    final whole = rounded.truncate();
    final cents = ((rounded - whole) * 100).round();
    final digits = whole.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ' ');
    final number = cents == 0 ? digits : '$digits,${cents.toString().padLeft(2, '0')}';
    return cfa ? '$number F CFA' : '$number €';
  }

  /// Symbole de la devise dans le formulaire d'offre.
  static String unit(String currency) => currency == 'XOF' ? 'FCFA' : '€';

  /// « 12,5 » → 12.5 ; null si invalide.
  static double? parse(String text) => double.tryParse(text.trim().replaceAll(',', '.'));
}
