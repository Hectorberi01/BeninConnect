/// Règles de validation locales (mêmes messages que l'API). Renvoient null si valide.
abstract final class FormValidators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _digit = RegExp(r'\d');
  static final _letter = RegExp(r'\p{L}', unicode: true);
  static final _sixDigits = RegExp(r'^\d{6}$');

  static String? required(String? value, String label) =>
      value == null || value.trim().isEmpty ? '$label est obligatoire.' : null;

  static String? length(String? value, String label, int min, int max) {
    final n = value?.trim().length ?? 0;
    if (n == 0) return '$label est obligatoire.';
    if (n < min) return '$label doit contenir au moins $min caractères.';
    if (n > max) return '$label ne doit pas dépasser $max caractères.';
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return "L'adresse email est obligatoire.";
    return _email.hasMatch(v) ? null : "L'adresse email n'est pas valide.";
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Le mot de passe est obligatoire.';
    if (value.length < 8) {
      return 'Le mot de passe doit contenir au moins 8 caractères.';
    }
    if (!_digit.hasMatch(value) || !_letter.hasMatch(value)) {
      return 'Le mot de passe doit contenir des lettres et au moins un chiffre.';
    }
    return null;
  }

  static String? confirmation(String password, String confirmation) =>
      password == confirmation ? null : 'Les mots de passe ne correspondent pas.';

  static String? verificationCode(String? value) =>
      _sixDigits.hasMatch(value?.trim() ?? '') ? null : 'Le code contient 6 chiffres.';
}
