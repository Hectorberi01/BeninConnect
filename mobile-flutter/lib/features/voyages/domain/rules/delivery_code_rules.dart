/// Code de remise à 6 chiffres (5 essais au plus).
abstract final class DeliveryCodeRules {
  static const length = 6;

  static bool valid(String code) => RegExp(r'^\d{6}$').hasMatch(code);
}
